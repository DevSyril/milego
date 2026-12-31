import 'package:budget_engine/budget_engine.dart';

enum ChallengeState { active, settled, dismissed }

final class StoredChallenge {
  const StoredChallenge(this.challenge, this.state);
  final Challenge challenge;
  final ChallengeState state;
}

/// A purchase the user wants to think about.
final class PostponedPurchase {
  PostponedPurchase({
    required this.id,
    this.name,
    required this.price,
    required this.envelopeId,
    required this.remindOn,
  }) {
    if (price <= 0) {
      throw ArgumentError.value(price, 'price', 'must be positive');
    }
  }

  final String id;
  final String? name;
  final int price;
  final String envelopeId;
  final Day remindOn;
}

enum MediaKind { photo, video }

final _mediaId = RegExp(r'^[A-Za-z0-9-]{1,64}$');

/// A photo or a video of a project. The file is kept outside the database,
/// named after [id].
final class ProjectMedia {
  ProjectMedia({
    required this.id,
    required this.projectId,
    required this.kind,
    required this.position,
  }) {
    // An imported one must not name a file somewhere else.
    if (_mediaId.stringMatch(id) != id) {
      throw ArgumentError('Invalid media id');
    }
  }

  final String id;
  final String projectId;
  final MediaKind kind;
  final int position;
}

/// How many photos and videos a project can have.
const maxProjectMedia = 10;

enum UsageKind { entry, afford }

/// Something the user did, measured on the phone only.
final class UsageEvent {
  UsageEvent(this.kind, this.on, {this.millis}) {
    if ((millis ?? 0) < 0) {
      throw ArgumentError.value(millis, 'millis', 'must not be negative');
    }
  }

  final UsageKind kind;
  final Day on;

  /// How long it took, when that is measured.
  final int? millis;
}

final class BudgetSettings {
  const BudgetSettings({
    this.startDay = 1,
    this.closedThrough,
    this.shownOn,
    this.shown,
    this.reconciledOn,
    this.isLocked = false,
    this.hidesAmounts = false,
    this.exportedOn,
    this.backupLaterOn,
    this.mainProjectId,
  });

  /// First day of the budget month, from 1 to 31.
  final int startDay;

  /// Last day whose ended periods were already handled.
  final Day? closedThrough;

  /// Last advice shown, and when.
  final Day? shownOn;
  final Advice? shown;

  /// Last time the budget was compared with the real money.
  final Day? reconciledOn;

  /// Whether the phone's own lock protects the app.
  final bool isLocked;

  /// Whether the home screen hides the amounts.
  final bool hidesAmounts;

  /// Last time a backup was saved.
  final Day? exportedOn;

  /// Last time the user put the backup off.
  final Day? backupLaterOn;

  /// The project put first. It may have ended since: see
  /// [BudgetSnapshot.activeProjects].
  final String? mainProjectId;

  BudgetSettings copyWith({
    bool? isLocked,
    bool? hidesAmounts,
    Day? exportedOn,
  }) => BudgetSettings(
    startDay: startDay,
    closedThrough: closedThrough,
    shownOn: shownOn,
    shown: shown,
    reconciledOn: reconciledOn,
    isLocked: isLocked ?? this.isLocked,
    hidesAmounts: hidesAmounts ?? this.hidesAmounts,
    exportedOn: exportedOn ?? this.exportedOn,
    backupLaterOn: backupLaterOn,
    mainProjectId: mainProjectId,
  );
}

/// How many projects can be active at once.
const maxActiveProjects = 3;

/// Everything the app stores. Balances are derived from [journal].
final class BudgetSnapshot {
  BudgetSnapshot({
    required this.journal,
    List<Envelope> envelopes = const [],
    List<Envelope> archivedEnvelopes = const [],
    List<Reserve> reserves = const [],
    List<Reserve> archivedReserves = const [],
    List<Project> projects = const [],
    List<StoredChallenge> challenges = const [],
    Map<String, Day> refusedAdvice = const {},
    List<PostponedPurchase> postponed = const [],
    List<UsageEvent> usage = const [],
    List<ProjectMedia> media = const [],
    this.settings = const BudgetSettings(),
  }) : envelopes = List.unmodifiable(envelopes),
       archivedEnvelopes = List.unmodifiable(archivedEnvelopes),
       reserves = List.unmodifiable(reserves),
       archivedReserves = List.unmodifiable(archivedReserves),
       projects = List.unmodifiable(projects),
       challenges = List.unmodifiable(challenges),
       refusedAdvice = Map.unmodifiable(refusedAdvice),
       postponed = List.unmodifiable(postponed),
       usage = List.unmodifiable(usage),
       media = List.unmodifiable(media);

  static final empty = BudgetSnapshot(journal: Journal([]));

  /// In the order the movements were recorded.
  final Journal journal;

  /// Sorted by position.
  final List<Envelope> envelopes;
  final List<Envelope> archivedEnvelopes;

  /// Sorted by due date.
  final List<Reserve> reserves;
  final List<Reserve> archivedReserves;

  /// Sorted by creation day.
  final List<Project> projects;

  /// Sorted by week.
  final List<StoredChallenge> challenges;
  final Map<String, Day> refusedAdvice;

  /// Sorted by reminder day.
  final List<PostponedPurchase> postponed;

  /// In the order it was recorded.
  final List<UsageEvent> usage;

  /// Sorted by project, then by position.
  final List<ProjectMedia> media;
  final BudgetSettings settings;

  BudgetSnapshot withSettings(BudgetSettings settings) =>
      _copyWith(settings: settings);

  BudgetSnapshot withMedia(List<ProjectMedia> media) => _copyWith(media: media);

  BudgetSnapshot _copyWith({
    BudgetSettings? settings,
    List<ProjectMedia>? media,
  }) => BudgetSnapshot(
    journal: journal,
    envelopes: envelopes,
    archivedEnvelopes: archivedEnvelopes,
    reserves: reserves,
    archivedReserves: archivedReserves,
    projects: projects,
    challenges: challenges,
    refusedAdvice: refusedAdvice,
    postponed: postponed,
    usage: usage,
    media: media ?? this.media,
    settings: settings ?? this.settings,
  );

  List<ProjectMedia> mediaOf(String projectId) => [
    for (final m in media)
      if (m.projectId == projectId) m,
  ];

  /// Those of the projects under way or paused: the others are no longer shown
  /// anywhere.
  List<ProjectMedia> get shownMedia {
    final open = {
      for (final p in projects)
        if (p.isActive || p.status == ProjectStatus.paused) p.id,
    };
    return [
      for (final m in media)
        if (open.contains(m.projectId)) m,
    ];
  }

  /// The main one first, then the oldest first.
  List<Project> get activeProjects {
    final active = projects.where((p) => p.isActive);
    final main = active
        .where((p) => p.id == settings.mainProjectId)
        .firstOrNull;
    return [?main, ...active.where((p) => p != main)];
  }

  /// The one the user put first, even while it is suspended: see
  /// [mainProjectOn].
  Project? get mainProject => activeProjects.firstOrNull;

  /// [activeProjects], with the suspended ones last.
  List<Project> activeProjectsOn(Day today) {
    final active = activeProjects;
    return [
      ...active.where((p) => p.isRunningOn(today)),
      ...active.where((p) => !p.isRunningOn(today)),
    ];
  }

  /// The one the home screen and the coach follow: while the main project is
  /// suspended, another one stands in for it.
  Project? mainProjectOn(Day today) => activeProjectsOn(today).firstOrNull;

  Challenge? get activeChallenge => challenges
      .where((c) => c.state == ChallengeState.active)
      .firstOrNull
      ?.challenge;

  AdviceHistory get adviceHistory => AdviceHistory(
    shownOn: settings.shownOn,
    shown: settings.shown,
    refusedOn: refusedAdvice,
  );
}

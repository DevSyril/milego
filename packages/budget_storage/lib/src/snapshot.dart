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

final class BudgetSettings {
  const BudgetSettings({
    this.startDay = 1,
    this.closedThrough,
    this.shownOn,
    this.shown,
    this.reconciledOn,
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
}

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
    this.settings = const BudgetSettings(),
  }) : envelopes = List.unmodifiable(envelopes),
       archivedEnvelopes = List.unmodifiable(archivedEnvelopes),
       reserves = List.unmodifiable(reserves),
       archivedReserves = List.unmodifiable(archivedReserves),
       projects = List.unmodifiable(projects),
       challenges = List.unmodifiable(challenges),
       refusedAdvice = Map.unmodifiable(refusedAdvice),
       postponed = List.unmodifiable(postponed);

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
  final BudgetSettings settings;

  Project? get activeProject => projects.where((p) => p.isActive).firstOrNull;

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

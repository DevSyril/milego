import 'package:budget_engine/budget_engine.dart';

enum ChallengeState { active, settled, dismissed }

final class StoredChallenge {
  const StoredChallenge(this.challenge, this.state);
  final Challenge challenge;
  final ChallengeState state;
}

final class BudgetSettings {
  const BudgetSettings({
    this.startDay = 1,
    this.closedThrough,
    this.shownOn,
    this.shown,
  });

  /// First day of the budget month, from 1 to 31.
  final int startDay;

  /// Last day whose ended periods were already handled.
  final Day? closedThrough;

  /// Last advice shown, and when.
  final Day? shownOn;
  final Advice? shown;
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
    this.settings = const BudgetSettings(),
  }) : envelopes = List.unmodifiable(envelopes),
       archivedEnvelopes = List.unmodifiable(archivedEnvelopes),
       reserves = List.unmodifiable(reserves),
       archivedReserves = List.unmodifiable(archivedReserves),
       projects = List.unmodifiable(projects),
       challenges = List.unmodifiable(challenges),
       refusedAdvice = Map.unmodifiable(refusedAdvice);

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

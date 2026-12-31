import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';

import '../../core/money.dart';
import '../../data/names.dart';
import '../entry/overspend.dart';
import '../project/project_view.dart';

final class AdviceView {
  const AdviceView(this.text, this.actionLabel);
  final String text;
  final String actionLabel;
}

/// The single advice to show today, if any.
Advice? todaysAdvice(BudgetSnapshot s, Day today) => adviceOfTheDay(
  evaluateRules(
    journal: s.journal,
    envelopes: s.envelopes,
    reserves: s.reserves,
    project: s.mainProjectOn(today),
    activeChallenge: s.activeChallenge,
    today: today,
    startDay: s.settings.startDay,
  ),
  s.adviceHistory,
  today,
);

AdviceView adviceViewOf(BudgetSnapshot s, Advice a, Day today) {
  final amount = formatFrancs(a.amount);
  switch (a.rule) {
    case AdviceRule.lateReserve:
      final name = pocketName(s, Pocket.reserve(a.targetId));
      return AdviceView(
        'Il manque $amount pour $name ce mois-ci.',
        'Compléter',
      );
    case AdviceRule.stalledProject:
      final name = pocketName(s, Pocket.project(a.targetId));
      return AdviceView('$name attend ta prochaine cotisation.', 'Cotiser');
    case AdviceRule.fastEnvelope:
      return AdviceView(_fastText(s, a, today), "Voir l'enveloppe");
    case AdviceRule.unusualRise:
      final name = pocketName(s, Pocket.envelope(a.targetId));
      return AdviceView(
        "$amount de plus que d'habitude en $name la semaine dernière.",
        'Lancer un défi',
      );
    case AdviceRule.smallExpenses:
      final name = pocketName(s, Pocket.envelope(a.targetId));
      return AdviceView(
        'Beaucoup de petites dépenses en $name : $amount en 3 semaines.',
        'Lancer un défi',
      );
    case AdviceRule.likelyLeftover:
      final name = pocketName(s, Pocket.envelope(a.targetId));
      return AdviceView(
        'Il restera sans doute $amount dans $name.',
        switch (projectNameIn(s, s.mainProjectOn(today)?.pocket, today)) {
          null => 'Verser au projet',
          final main => 'Verser à $main',
        },
      );
  }
}

String _fastText(BudgetSnapshot s, Advice a, Day today) {
  final e = s.envelopes.firstWhere((e) => e.id == a.targetId);
  if (a.amount > 0) {
    final end = e.periodOf(today, s.settings.startDay).end.day;
    return '${e.name} part vite. ${formatFrancs(a.amount)} par jour suffisent '
        "jusqu'au ${end == 1 ? '1er' : end}.";
  }
  final left = availableIn(s, e, today);
  if (left < 0) return 'Il manque ${formatFrancs(-left)} dans ${e.name}.';
  return left == 0
      ? '${e.name} est vide pour cette période.'
      : '${e.name} part vite. Il y reste ${formatFrancs(left)}.';
}

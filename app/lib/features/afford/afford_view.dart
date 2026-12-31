import 'dart:math';

import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';

import '../../core/money.dart';
import '../../core/of_name.dart';
import '../entry/overspend.dart';
import '../project/project_view.dart';

/// The answer to "can I afford it?", in words.
final class AffordAnswer {
  const AffordAnswer(
    this.plan,
    this.title,
    this.lines, {
    this.overWeek = 0,
    this.projectName,
  });

  final Affordability plan;
  final String title;
  final List<String> lines;

  /// What the purchase takes from the next weeks of a weekly envelope.
  final int overWeek;

  /// Only when there are several projects.
  final String? projectName;

  bool get canBuy => plan.verdict != Verdict.notNow;

  bool sameAs(AffordAnswer other) =>
      title == other.title && lines.join('\n') == other.lines.join('\n');
}

/// The projects that can complete a purchase, the main one first. Fewer than
/// two when there is nothing to choose.
List<Project> projectsToAsk(BudgetSnapshot s, Affordability plan, Day today) {
  if (plan.fromProject == 0 && plan.missing == 0) return const [];
  return [
    for (final p in openProjects(s, today))
      if (s.journal.balance(p.pocket) > 0) p,
  ];
}

/// [project] completes the price, or the one put first.
AffordAnswer affordAnswerOf(
  BudgetSnapshot s,
  Envelope e,
  int price,
  Day today, {
  Project? project,
}) {
  final helper = project ?? followedProject(s, today);
  final name = projectNameIn(s, helper?.pocket, today);
  final startDay = s.settings.startDay;
  final plan = checkAffordability(
    price: price,
    envelope: e,
    journal: s.journal,
    project: helper,
    today: today,
    startDay: startDay,
  );
  final int overWeek = max(
    0,
    plan.fromEnvelope - max(0, availableIn(s, e, today)),
  );
  final fromProject = formatFrancs(plan.fromProject);
  final sources = [
    if (plan.fromUnallocated > 0)
      '${formatFrancs(plan.fromUnallocated)} viennent de À répartir.',
    if (plan.fromProject > 0)
      '$fromProject viennent ${ofName(name ?? 'ton projet')}.',
  ];
  return switch (plan.verdict) {
    Verdict.yes when overWeek > 0 => AffordAnswer(plan, 'Oui', [
      'Tu dépasses de ${formatFrancs(overWeek)} cette semaine.',
      '$laterWeeksText.',
    ], overWeek: overWeek),
    Verdict.yes => AffordAnswer(plan, 'Oui', [_whatIsLeft(s, e, plan, today)]),
    Verdict.yesWithTradeoff => AffordAnswer(
      plan,
      'Oui, avec un arbitrage',
      sources,
    ),
    Verdict.delaysProject => AffordAnswer(
      plan,
      switch (plan.projectDelayDays) {
        null => 'Possible, avec $fromProject ${ofName(name ?? 'ton projet')}',
        0 =>
          "Possible, sans changer la date d'arrivée "
              '${ofName(name ?? 'ton projet')}',
        1 => "Possible, mais ${name ?? 'ton projet'} recule d'un jour",
        final days =>
          'Possible, mais ${name ?? 'ton projet'} recule de $days jours',
      },
      sources,
      projectName: name,
    ),
    Verdict.notNow => AffordAnswer(plan, 'Pas maintenant', [
      'Il manque ${formatFrancs(plan.missing)}.',
    ]),
  };
}

String _whatIsLeft(
  BudgetSnapshot s,
  Envelope e,
  Affordability plan,
  Day today,
) {
  final available = max(0, availableIn(s, e, today));
  final pace = plan.paceAfter ?? 0;
  final end = e.periodOf(today, s.settings.startDay).end.day;
  return pace > 0
      ? 'Il te restera ${formatFrancs(pace)} par jour dans ${e.name}, '
            "jusqu'au ${end == 1 ? '1er' : end}."
      : 'Il te restera ${formatFrancs(available - plan.fromEnvelope)} dans '
            '${e.name}.';
}

/// Purchases to think about again today.
List<PostponedPurchase> duePurchases(BudgetSnapshot s, Day today) => [
  for (final p in s.postponed)
    if (p.remindOn <= today) p,
];

String wishText(PostponedPurchase p) => p.name == null
    ? 'Toujours envie de ton achat de ${formatFrancs(p.price)} ?'
    : 'Toujours envie de ${p.name} ?';

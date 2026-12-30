import 'package:budget_engine/budget_engine.dart';
import 'package:test/test.dart';

final created = Day(2027, 1, 1);
int _n = 0;

Envelope env(String id,
        {bool essential = false,
        int position = 0,
        EnvelopeType type = EnvelopeType.daily,
        EnvelopePeriod period = EnvelopePeriod.month,
        Day? createdOn}) =>
    Envelope(
        id: id,
        name: id,
        position: position,
        createdOn: createdOn ?? created,
        essential: essential,
        type: type,
        period: period);

final fun = env('fun');
final reserve =
    Reserve(id: 'r', name: 'Assurance', target: 45000, due: Day(2027, 6, 15));

Project project({Day? createdOn}) => Project(
    id: 'moto',
    name: 'Moto',
    target: 500000,
    plannedMonthly: 30000,
    createdOn: createdOn ?? created);

Movement fund(int amount, Day on, {Envelope? into}) => Movement(
    id: 'm${_n++}',
    kind: MovementKind.transfer,
    date: on,
    amount: amount,
    from: Pocket.unallocated,
    to: (into ?? fun).pocket);

Movement expense(int amount, Day on, {Envelope? from}) => Movement(
    id: 'm${_n++}',
    kind: MovementKind.expense,
    date: on,
    amount: amount,
    from: (from ?? fun).pocket);

List<Advice> evaluate(List<Movement> movements, Day today,
        {List<Envelope>? envelopes,
        List<Reserve> reserves = const [],
        Project? project,
        Challenge? activeChallenge}) =>
    evaluateRules(
        journal: Journal(movements),
        envelopes: envelopes ?? [fun],
        reserves: reserves,
        project: project,
        activeChallenge: activeChallenge,
        today: today,
        startDay: 1);

List<AdviceRule> rules(List<Advice> advice) => [for (final a in advice) a.rule];

void main() {
  group('enveloppe trop rapide', () {
    List<Advice> at10April(int spent) => evaluate([
          fund(30000, Day(2027, 4, 1)),
          expense(spent, Day(2027, 4, 5)),
        ], Day(2027, 4, 10));

    test('20 points d\'avance exactement', () {
      final a = at10April(16000).single;
      expect(a.rule, AdviceRule.fastEnvelope);
      expect(a.targetId, 'fun');
      expect(a.amount, 600);
    });
    test('juste en dessous', () => expect(at10April(15900), isEmpty));
    test('enveloppe à découvert', () {
      final a = evaluate([expense(500, Day(2027, 4, 28))], Day(2027, 4, 29));
      expect(rules(a), [AdviceRule.fastEnvelope]);
    });
    test('loyer payé le 1er', () {
      final rent = env('rent', type: EnvelopeType.singlePayment);
      final a = evaluate(
          [
            fund(40000, Day(2027, 4, 1), into: rent),
            expense(40000, Day(2027, 4, 1), from: rent),
          ],
          Day(2027, 4, 1),
          envelopes: [rent]);
      expect(a, isEmpty);
    });
  });

  test('réserve en retard à 7 jours de la fin', () {
    List<Advice> on(int day) =>
        evaluate([], Day(2027, 4, day), envelopes: [], reserves: [reserve]);
    expect(on(23), isEmpty);
    final a = on(24).single;
    expect(
        (a.rule, a.targetId, a.amount), (AdviceRule.lateReserve, 'r', 15000));
  });

  test('projet à l\'arrêt', () {
    List<Advice> on(Day d) =>
        evaluate([], d, envelopes: [], project: project());
    expect(on(Day(2027, 2, 4)), isEmpty);
    expect(rules(on(Day(2027, 2, 5))), [AdviceRule.stalledProject]);
  });

  group('hausse inhabituelle', () {
    final today = Day(2027, 4, 7);
    List<Movement> weeks(int last) => [
          fund(500000, created),
          for (final d in [
            Day(2027, 3, 1),
            Day(2027, 3, 8),
            Day(2027, 3, 15),
            Day(2027, 3, 22),
          ])
            expense(10000, d),
          expense(last, Day(2027, 3, 29)),
        ];

    test('30 % exactement', () {
      final a = evaluate(weeks(13000), today).single;
      expect((a.rule, a.amount), (AdviceRule.unusualRise, 3000));
    });
    test('juste en dessous',
        () => expect(evaluate(weeks(12999), today), isEmpty));
    test('défi en cours, essentielle ou trop récente', () {
      final challenge = proposeChallenge(fun, Journal(weeks(13000)), today);
      expect(
          evaluate(weeks(13000), today, activeChallenge: challenge), isEmpty);
      expect(
          evaluate(weeks(13000), today,
              envelopes: [env('fun', essential: true)]),
          isEmpty);
      expect(
          evaluate(weeks(13000), today,
              envelopes: [env('fun', createdOn: Day(2027, 3, 8))]),
          isEmpty);
    });
  });

  test('petites dépenses répétées trois semaines de suite', () {
    List<Advice> withLastWeek(int count) => evaluate([
          fund(500000, created),
          for (final monday in [Day(2027, 3, 15), Day(2027, 3, 22)])
            for (var i = 0; i < 5; i++) expense(100, monday.addDays(i)),
          for (var i = 0; i < count; i++) expense(100, Day(2027, 3, 29)),
          expense(500, Day(2027, 3, 1)),
          expense(500, Day(2027, 3, 8)),
        ], Day(2027, 4, 7));
    final a = withLastWeek(5).single;
    expect((a.rule, a.amount), (AdviceRule.smallExpenses, 1500));
    expect(withLastWeek(4), isEmpty);
  });

  group('reste probable', () {
    List<Advice> at(Day today,
            {Envelope? envelope, bool withProject = true, int spent = 6000}) =>
        evaluate(
            [
              fund(10000, Day(2027, 4, 1)),
              expense(spent, Day(2027, 4, 2)),
            ],
            today,
            envelopes: [envelope ?? fun],
            project: withProject ? project(createdOn: Day(2027, 4, 1)) : null);

    test('60 % dépensés à 5 jours de la fin', () {
      final a = at(Day(2027, 4, 26)).single;
      expect((a.rule, a.amount), (AdviceRule.likelyLeftover, 4000));
    });
    test('trop tôt, 70 % dépensés, ou sans projet', () {
      expect(at(Day(2027, 4, 25)), isEmpty);
      expect(at(Day(2027, 4, 26), spent: 7000), isEmpty);
      expect(at(Day(2027, 4, 26), withProject: false), isEmpty);
    });
    test('essentielle, hebdomadaire ou paiement unique', () {
      for (final e in [
        env('fun', essential: true),
        env('fun', period: EnvelopePeriod.week),
        env('fun', type: EnvelopeType.singlePayment),
      ]) {
        expect(at(Day(2027, 4, 26), envelope: e), isEmpty);
      }
    });
  });

  test('triés par priorité, puis par position', () {
    final second = env('second', position: 1);
    final a = evaluate(
        [
          expense(500, Day(2027, 4, 28), from: second),
          expense(500, Day(2027, 4, 28)),
        ],
        Day(2027, 4, 29),
        envelopes: [second, fun],
        reserves: [reserve],
        project: project());
    expect([
      for (final x in a) x.key
    ], [
      'lateReserve:r',
      'fastEnvelope:fun',
      'fastEnvelope:second',
      'stalledProject:moto',
    ]);
  });

  group('conseil du jour', () {
    const first = Advice(AdviceRule.lateReserve, 'r', 15000);
    const second = Advice(AdviceRule.stalledProject, 'moto', 0);
    final day = Day(2027, 4, 1);

    test('le plus prioritaire', () {
      expect(
          adviceOfTheDay([first, second], const AdviceHistory(), day), first);
      expect(adviceOfTheDay([], const AdviceHistory(), day), isNull);
    });
    test('refusé : masqué 14 jours', () {
      final history = AdviceHistory(refusedOn: {first.key: day});
      expect(adviceOfTheDay([first], history, Day(2027, 4, 14)), isNull);
      expect(adviceOfTheDay([first], history, Day(2027, 4, 15)), first);
      expect(adviceOfTheDay([first, second], history, Day(2027, 4, 2)), second);
    });
    test('un seul par jour', () {
      final shown = AdviceHistory(shownOn: day, shown: second);
      expect(adviceOfTheDay([first, second], shown, day), second);
      expect(adviceOfTheDay([first, second], shown, day.addDays(1)), first);
    });
    test('refusé ou résolu le jour même : rien jusqu\'au lendemain', () {
      final refused = AdviceHistory(
          shownOn: day, shown: first, refusedOn: {first.key: day});
      expect(adviceOfTheDay([first, second], refused, day), isNull);
      expect(adviceOfTheDay([first, second], refused, day.addDays(1)), second);
      final solved = AdviceHistory(shownOn: day, shown: first);
      expect(adviceOfTheDay([second], solved, day), isNull);
    });
  });

  test('un point hebdomadaire ne fausse pas les règles 2 et 6', () {
    final e = Envelope(
        id: 'fun', name: 'fun', position: 0, createdOn: Day(2027, 1, 1));
    Movement m(String id, MovementKind kind, int amount, Day on,
            {bool into = false}) =>
        Movement(
            id: id,
            kind: kind,
            date: on,
            amount: amount,
            from: into ? null : e.pocket,
            to: into ? e.pocket : null);
    final j = Journal([
      m('o', MovementKind.opening, 30000, Day(2027, 4, 1), into: true),
      m('e', MovementKind.expense, 9000, Day(2027, 4, 5)),
      m('a', MovementKind.adjustment, 15000, Day(2027, 4, 9)),
    ]);
    List<Advice> on(Day today, Journal j) => evaluateRules(
        journal: j,
        envelopes: [e],
        reserves: [],
        project: Project(
            id: 'p',
            name: 'p',
            target: 100000,
            plannedMonthly: 1000,
            createdOn: Day(2027, 4, 1)),
        today: today,
        startDay: 1);
    // 9 000 of 30 000 after a third of the month: nothing is too fast.
    expect(on(Day(2027, 4, 10), j), isEmpty);

    // 9 000 of 30 000 at the end: the 2 000 left are a likely leftover.
    final late =
        j.adding([m('b', MovementKind.adjustment, 4000, Day(2027, 4, 20))]);
    final advice = on(Day(2027, 4, 27), late).single;
    expect((advice.rule, advice.amount), (AdviceRule.likelyLeftover, 2000));
  });

  test('projet neuf sans cotisation prévue : le coach se tait 35 jours', () {
    final p = Project(
        id: 'p',
        name: 'p',
        target: 100000,
        plannedMonthly: 0,
        createdOn: Day(2027, 4, 1));
    expect(evaluate([], Day(2027, 4, 1), project: p), isEmpty);
    expect(evaluate([], Day(2027, 5, 5), project: p), isEmpty);
    expect(rules(evaluate([], Day(2027, 5, 6), project: p)),
        [AdviceRule.stalledProject]);
  });
}

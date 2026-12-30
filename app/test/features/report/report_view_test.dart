import 'package:budget_engine/budget_engine.dart';
import 'package:budget_storage/budget_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milego/core/dates.dart';
import 'package:milego/features/report/report_view.dart';

import '../../support.dart';

const nb = '\u202F';

void main() {
  final food = envelope('food', name: 'Alimentation');
  final fun = envelope('fun', name: 'Loisirs', position: 1);
  final moto = project();
  Movement spent(Pocket from, int amount, Day on) =>
      movement(MovementKind.expense, amount, from: from, on: on);
  Movement income(int amount, Day on, [String? source]) => movement(
    MovementKind.income,
    amount,
    to: Pocket.unallocated,
    on: on,
    note: source,
  );
  BudgetSnapshot budget(List<Movement> movements, {int startDay = 1}) =>
      BudgetSnapshot(
        envelopes: [food],
        archivedEnvelopes: [fun],
        projects: [moto],
        settings: BudgetSettings(startDay: startDay),
        journal: Journal(movements),
      );
  // 2027-04-10 is a Saturday.
  Report month(BudgetSnapshot s, {Day? on, Day? today}) =>
      reportOf(s, Span.month, on ?? testDay, today: today ?? testDay);

  test('dépensé : par poche, la plus grosse d\'abord, archivée comprise', () {
    final r = month(
      budget([
        movement(
          MovementKind.opening,
          90000,
          to: Pocket.unallocated,
          on: Day(2027, 4, 1),
        ),
        movement(
          MovementKind.transfer,
          20000,
          from: Pocket.unallocated,
          to: moto.pocket,
          on: Day(2027, 4, 2),
        ),
        spent(food.pocket, 1000, Day(2027, 4, 1)),
        spent(food.pocket, 2000, Day(2027, 4, 30)),
        spent(fun.pocket, 5000, Day(2027, 4, 5)),
        movement(
          MovementKind.adjustment,
          500,
          from: food.pocket,
          on: Day(2027, 4, 6),
        ),
        movement(
          MovementKind.adjustment,
          700,
          to: Pocket.unallocated,
          on: Day(2027, 4, 6),
        ),
        spent(food.pocket, 9999, Day(2027, 3, 31)),
        spent(food.pocket, 9999, Day(2027, 5, 1)),
      ]),
    );
    expect(
      [for (final s in r.shares) (s.pocket, s.name, s.amount)],
      [
        (fun.pocket, 'Loisirs', 5000),
        (food.pocket, 'Alimentation', 3000),
        (null, 'Dépenses non notées', 500),
      ],
    );
    expect(r.spent, 8500);
    expect(r.received, 0);
  });

  test('reçu : par source, sans l\'argent de départ', () {
    final r = month(
      budget([
        movement(MovementKind.opening, 90000, to: Pocket.unallocated),
        income(1000, Day(2027, 4, 1)),
        income(50000, Day(2027, 4, 2), 'Salaire'),
        income(3000, Day(2027, 4, 3), 'Vente'),
        income(3000, Day(2027, 4, 4), 'Vente'),
      ]),
    );
    expect(
      [for (final s in r.sources) (s.name, s.amount)],
      [('Salaire', 50000), ('Vente', 6000), ('Sans source', 1000)],
    );
    expect(r.received, 57000);
  });

  test('les barres couvrent la période, sans trou ni doublon', () {
    for (final startDay in [1, 25, 31]) {
      final s = budget([
        for (var i = 0; i < 800; i++)
          spent(food.pocket, 1, Day(2026, 1, 1).addDays(i)),
      ], startDay: startDay);
      for (final span in Span.values) {
        for (final d in [testDay, Day(2027, 1, 30), Day(2027, 2, 28)]) {
          final r = reportOf(s, span, d, today: Day(2028, 1, 1));
          expect(r.period.contains(d), isTrue);
          expect(r.bars.first.range.start, r.period.start);
          expect(r.bars.last.range.end, r.period.end);
          for (var i = 1; i < r.bars.length; i++) {
            expect(r.bars[i].range.start, r.bars[i - 1].range.end.addDays(1));
          }
          expect(r.bars.fold(0, (sum, b) => sum + b.amount), r.spent);
          if (span == Span.week) expect(r.bars, hasLength(7));
          if (span == Span.year) expect(r.bars, hasLength(12));
        }
      }
    }
  });

  test('titres et noms des barres', () {
    final s = budget([]);
    Report at(Span span, [Day? d]) =>
        reportOf(s, span, d ?? testDay, today: testDay);
    expect(at(Span.week).title, '5 au 11 avril');
    expect(at(Span.week, Day(2027, 4, 1)).title, '29 mars au 4 avril');
    expect(at(Span.month).title, 'avril');
    expect(at(Span.month, Day(2026, 4, 1)).title, 'avril 2026');
    expect(at(Span.year).title, '2027');
    expect(at(Span.week).bars.first.name, 'lundi 5 avril');
    expect(
      [for (final b in at(Span.month).bars) b.label],
      ['1-4', '5-11', '12-18', '19-25', '26-30'],
    );
    expect(at(Span.month).bars.first.name, 'du 1er au 4 avril');
    expect(at(Span.year).bars[1].name, 'février');
    expect(
      formatRange(Period(Day(2026, 12, 28), Day(2027, 1, 3)), today: testDay),
      '28 décembre 2026 au 3 janvier',
    );
  });

  test('comparaison au même nombre de jours', () {
    final movements = [
      spent(food.pocket, 4000, Day(2027, 3, 1)),
      spent(food.pocket, 7000, Day(2027, 3, 11)),
      spent(food.pocket, 1000, Day(2027, 4, 2)),
    ];
    expect(
      month(budget(movements)).comparison,
      "3${nb}000${nb}F de moins qu'au même moment du mois d'avant.",
    );
    // April is over: all of March counts.
    expect(
      month(budget(movements), today: Day(2027, 5, 2)).comparison,
      "10${nb}000${nb}F de moins que le mois d'avant.",
    );
    // February is not known from its first day.
    expect(month(budget(movements), on: Day(2027, 3, 5)).comparison, isNull);
    expect(month(budget([])).comparison, isNull);
  });

  test('on recule jusqu\'au premier mouvement, jamais dans le futur', () {
    final s = budget([spent(food.pocket, 1, Day(2027, 3, 31))]);
    expect((month(s).hasBefore, month(s).hasAfter), (true, false));
    final march = month(s, on: Day(2027, 3, 1));
    expect((march.hasBefore, march.hasAfter), (false, true));
    expect(month(budget([])).hasBefore, isFalse);
  });

  test('un pourcentage de rien est 0', () => expect(percentOf(0, 0), 0));
}

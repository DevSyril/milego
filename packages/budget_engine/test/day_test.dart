import 'package:budget_engine/budget_engine.dart';
import 'package:test/test.dart';

void main() {
  test('mois budgétaire commençant le 25', () {
    expect(budgetMonthOf(Day(2026, 12, 30), 25),
        Period(Day(2026, 12, 25), Day(2027, 1, 24)));
    expect(budgetMonthOf(Day(2026, 12, 24), 25).end, Day(2026, 12, 24));
  });
  test('jour de début absent du mois', () {
    expect(budgetMonthOf(Day(2027, 2, 10), 31),
        Period(Day(2027, 1, 31), Day(2027, 2, 27)));
    expect(budgetMonthOf(Day(2027, 2, 28), 31),
        Period(Day(2027, 2, 28), Day(2027, 3, 30)));
  });
  test('jour de début hors limites refusé', () {
    expect(() => budgetMonthOf(Day(2027, 2, 10), 0), throwsArgumentError);
    expect(() => budgetMonthOf(Day(2027, 2, 10), 32), throwsArgumentError);
  });
  test('semaine du lundi au dimanche', () {
    final week = Period(Day(2027, 4, 5), Day(2027, 4, 11));
    expect(weekOf(Day(2027, 4, 8)), week);
    expect(weekOf(Day(2027, 4, 5)), week);
    expect(weekOf(Day(2027, 4, 11)), week);
  });
  test('jours restants et écoulés, aujourd\'hui inclus', () {
    final april = budgetMonthOf(Day(2027, 4, 22), 1);
    expect(april.length, 30);
    expect(april.daysLeft(Day(2027, 4, 22)), 9);
    expect(april.daysElapsed(Day(2027, 4, 22)), 22);
  });
  test('bornes de période incluses', () {
    final april = budgetMonthOf(Day(2027, 4, 22), 1);
    expect(april.contains(Day(2027, 4, 1)), isTrue);
    expect(april.contains(Day(2027, 4, 30)), isTrue);
    expect(april.contains(Day(2027, 5, 1)), isFalse);
  });
  test('mois jusqu\'à l\'échéance', () {
    expect(budgetMonthsUntil(Day(2027, 1, 10), Day(2027, 6, 15), 1), 6);
    expect(budgetMonthsUntil(Day(2027, 7, 1), Day(2027, 6, 15), 1), 1);
    expect(budgetMonthsUntil(Day(2026, 12, 30), Day(2027, 1, 25), 25), 2);
  });
  test('ajout de mois limité au dernier jour', () {
    expect(Day(2027, 1, 31).addMonths(1), Day(2027, 2, 28));
    expect(Day(2027, 1, 15).addMonths(-3), Day(2026, 10, 15));
  });
  test('date inexistante refusée', () {
    expect(() => Day(2027, 2, 30), throwsArgumentError);
  });
  test('ordre et écarts', () {
    expect(Day(2027, 4, 1).daysSince(Day(2027, 1, 1)), 90);
    expect(Day(2027, 4, 1) > Day(2027, 3, 31), isTrue);
    expect(Day(2027, 4, 30).isLastOfMonth, isTrue);
    expect(Day(2027, 4, 5).weekday, 1);
  });

  test('lecture d\'une date ISO', () {
    expect(Day.parse('2027-04-05'), Day(2027, 4, 5));
    expect(Day.parse(Day(2027, 12, 31).toString()), Day(2027, 12, 31));
    for (final bad in [
      '',
      '2027-4-5',
      '2027-02-30',
      '2027-04-05T00:00',
      ' 2027-04-05',
      '2027-04-05\n',
    ]) {
      expect(() => Day.parse(bad), throwsFormatException, reason: bad);
    }
  });
}

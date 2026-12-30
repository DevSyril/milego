import 'package:budget_engine/budget_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milego/core/dates.dart';
import 'package:milego/core/money.dart';

void main() {
  test('les montants sont groupés par milliers, sans coupure possible', () {
    const s = '\u202F';
    expect(formatFrancs(0), '0${s}F');
    expect(formatFrancs(800), '800${s}F');
    expect(formatFrancs(1300), '1${s}300${s}F');
    expect(formatFrancs(1234567), '1${s}234${s}567${s}F');
    expect(formatFrancs(-2000), '-2${s}000${s}F');
  });

  test('les dates proches sont dites simplement', () {
    final today = Day(2027, 5, 20);
    String f(Day d) => formatDay(d, today: today);
    expect(f(today), 'aujourd\'hui');
    expect(f(Day(2027, 5, 19)), 'hier');
    expect(f(Day(2027, 5, 14)), '14 mai');
    expect(f(Day(2027, 6, 1)), '1er juin');
    expect(f(Day(2028, 5, 14)), '14 mai 2028');
  });
}

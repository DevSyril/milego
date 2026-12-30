/// Narrow no-break space, so an amount never wraps.
const _space = '\u202F';

/// `1300` becomes `1 300 F`.
String formatFrancs(int amount) {
  final digits = '${amount.abs()}';
  final groups = StringBuffer(amount < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) groups.write(_space);
    groups.write(digits[i]);
  }
  return '$groups${_space}F';
}

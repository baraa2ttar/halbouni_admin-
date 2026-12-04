/// Formats [amount] as a whole-number price in the NEW Syrian pound (SYP).
///
/// - Rounds to the nearest whole number.
/// - Inserts a comma as the thousands separator.
/// - Appends the " SYP" suffix.
/// - Clamps negative values to 0.
/// - The result never contains "$" or ".".
String formatSyp(num amount) {
  final rounded = amount < 0 ? 0 : amount.round();
  return '${_groupDigits(rounded)} SYP';
}

String _groupDigits(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i != 0 && (digits.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

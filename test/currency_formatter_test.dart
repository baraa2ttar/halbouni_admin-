import 'package:flutter_test/flutter_test.dart';
import 'package:halbouni_admin/core/utils/currency_formatter.dart';

void main() {
  group('formatSyp', () {
    test('formats whole numbers with the SYP suffix', () {
      expect(formatSyp(0), '0 SYP');
      expect(formatSyp(25), '25 SYP');
      expect(formatSyp(1250), '1,250 SYP');
      expect(formatSyp(1250000), '1,250,000 SYP');
    });

    test('rounds to a whole number', () {
      expect(formatSyp(1249.4), '1,249 SYP');
      expect(formatSyp(1250.7), '1,251 SYP');
    });

    test('clamps negatives to zero', () {
      expect(formatSyp(-10), '0 SYP');
      expect(formatSyp(-0.5), '0 SYP');
    });

    test('never contains a dollar sign or decimal point', () {
      final result = formatSyp(9876543.21);

      expect(result, '9,876,543 SYP');
      expect(result.contains(r'$'), isFalse);
      expect(result.contains('.'), isFalse);
    });
  });
}

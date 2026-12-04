import 'package:flutter_test/flutter_test.dart';
import 'package:halbouni_admin/features/books/presentation/validators/book_validators.dart';

void main() {
  group('validateBookPrice', () {
    test('accepts a whole number greater than zero', () {
      expect(validateBookPrice('1'), isNull);
      expect(validateBookPrice('1500'), isNull);
    });

    test('rejects empty, decimal, zero and negative prices', () {
      expect(validateBookPrice(''), 'Price is required');
      expect(validateBookPrice('12.5'), 'Price must be a whole number');
      expect(validateBookPrice('0'), 'Price must be greater than 0');
      expect(validateBookPrice('-5'), 'Price must be greater than 0');
    });
  });

  group('validateBookStock', () {
    test('accepts a whole number of zero or more', () {
      expect(validateBookStock('0'), isNull);
      expect(validateBookStock('12'), isNull);
    });

    test('requires stock and rejects decimal/negative values', () {
      expect(validateBookStock(''), 'Stock is required');
      expect(validateBookStock('1.5'), 'Stock must be a whole number');
      expect(validateBookStock('-1'), 'Stock cannot be negative');
    });
  });
}

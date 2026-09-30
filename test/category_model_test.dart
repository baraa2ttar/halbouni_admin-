import 'package:flutter_test/flutter_test.dart';
import 'package:halbouni_admin/features/categories/data/models/category_model.dart';

void main() {
  group('CategoryModel', () {
    test('fromJson maps fields correctly', () {
      final model = CategoryModel.fromJson({
        'id': 'cat-1',
        'name': 'Fiction',
      });

      expect(model.id, 'cat-1');
      expect(model.name, 'Fiction');
    });

    test('toJson returns name', () {
      const model = CategoryModel(id: 'cat-1', name: 'Fiction');
      expect(model.toJson(), {'name': 'Fiction'});
    });
  });
}

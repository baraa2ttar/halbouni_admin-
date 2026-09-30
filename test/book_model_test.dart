import 'package:flutter_test/flutter_test.dart';
import 'package:halbouni_admin/features/books/data/models/book_model.dart';

void main() {
  group('BookModel', () {
    test('fromJson maps nested relations', () {
      final model = BookModel.fromJson({
        'id': 'book-1',
        'name': 'Test Book',
        'price': 19.99,
        'image_url': 'https://example.com/cover.jpg',
        'category_id': 'cat-1',
        'categories': {'name': 'Fiction'},
        'is_featured': true,
        'rating': 4.5,
        'book_details': {
          'author': 'Author Name',
          'isbn': '123',
          'publisher': 'Publisher',
          'page_count': 200,
          'preview_link': 'https://example.com',
        },
        'created_at': '2024-01-01T00:00:00Z',
      });

      expect(model.id, 'book-1');
      expect(model.name, 'Test Book');
      expect(model.categoryName, 'Fiction');
      expect(model.author, 'Author Name');
      expect(model.pageCount, 200);
    });
  });
}

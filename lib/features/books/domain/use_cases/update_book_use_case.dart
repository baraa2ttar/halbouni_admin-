import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';
import '../entities/book_entity.dart';
import '../repos/books_repo.dart';

class UpdateBookParams extends Equatable {
  final String id;
  final BookEntity book;

  const UpdateBookParams({required this.id, required this.book});

  @override
  List<Object?> get props => [id, book];
}

class UpdateBookUseCase extends UseCase<void, UpdateBookParams> {
  final BooksRepo booksRepo;

  UpdateBookUseCase(this.booksRepo);

  @override
  Future<Either<Failure, void>> call([UpdateBookParams? param]) async {
    final book = param!.book;
    return booksRepo.updateBook(param.id, {
      'name': book.name,
      'description': book.description,
      'price': book.price,
      'image_url': book.imageUrl,
      'category_id': book.categoryId,
      'is_featured': book.isFeatured,
      'rating': book.rating,
      'stock_quantity': book.stockQuantity,
      'author': book.author,
      'isbn': book.isbn,
      'publisher': book.publisher,
      'page_count': book.pageCount,
      'preview_link': book.previewLink,
    });
  }
}

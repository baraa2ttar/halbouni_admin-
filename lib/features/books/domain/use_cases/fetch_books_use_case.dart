import 'package:dartz/dartz.dart';

import '../../../../core/entities/paged_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';
import '../entities/book_entity.dart';
import '../repos/books_repo.dart';

class FetchBooksUseCase
    extends UseCase<PagedResult<BookEntity>, BookQuery> {
  final BooksRepo booksRepo;

  FetchBooksUseCase(this.booksRepo);

  @override
  Future<Either<Failure, PagedResult<BookEntity>>> call([
    BookQuery? param,
  ]) async {
    return booksRepo.fetchBooks(param ?? const BookQuery());
  }
}

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';
import '../entities/book_entity.dart';
import '../repos/books_repo.dart';

class FetchBookByIdUseCase extends UseCase<BookEntity, String> {
  final BooksRepo booksRepo;

  FetchBookByIdUseCase(this.booksRepo);

  @override
  Future<Either<Failure, BookEntity>> call([String? param]) async {
    return booksRepo.fetchBookById(param!);
  }
}

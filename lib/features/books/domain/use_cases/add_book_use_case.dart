import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';
import '../entities/book_entity.dart';
import '../repos/books_repo.dart';

class AddBookUseCase extends UseCase<void, BookEntity> {
  final BooksRepo booksRepo;

  AddBookUseCase(this.booksRepo);

  @override
  Future<Either<Failure, void>> call([BookEntity? param]) async {
    return booksRepo.addBook(param!);
  }
}

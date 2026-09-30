import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';
import '../repos/books_repo.dart';

class SetBookActiveParams extends Equatable {
  final String bookId;
  final bool isActive;

  const SetBookActiveParams({required this.bookId, required this.isActive});

  @override
  List<Object?> get props => [bookId, isActive];
}

/// Archives or restores a book.
///
/// Named for what it does rather than "delete", because it flips
/// `products.is_active` and leaves the row (and its order history) intact.
class SetBookActiveUseCase extends UseCase<void, SetBookActiveParams> {
  final BooksRepo booksRepo;

  SetBookActiveUseCase(this.booksRepo);

  @override
  Future<Either<Failure, void>> call([SetBookActiveParams? param]) async {
    return booksRepo.setBookActive(param!.bookId, param.isActive);
  }
}

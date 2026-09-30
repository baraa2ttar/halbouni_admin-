import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';
import '../repos/books_repo.dart';

class UpdatePriceParams extends Equatable {
  final String bookId;
  final double newPrice;

  const UpdatePriceParams({required this.bookId, required this.newPrice});

  @override
  List<Object?> get props => [bookId, newPrice];
}

class UpdatePriceUseCase extends UseCase<void, UpdatePriceParams> {
  final BooksRepo booksRepo;

  UpdatePriceUseCase(this.booksRepo);

  @override
  Future<Either<Failure, void>> call([UpdatePriceParams? param]) async {
    // Same rule the form enforces: a price has to be a real, strictly
    // positive number. NaN and infinities are rejected here too so the
    // inline table editor cannot write them straight to the database.
    if (!param!.newPrice.isFinite || param.newPrice <= 0) {
      return left(const ValidationFailure('Price must be greater than 0.'));
    }

    return booksRepo.updateBook(
      param.bookId,
      {'price': param.newPrice},
    );
  }
}

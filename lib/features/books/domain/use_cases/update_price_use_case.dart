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
    // Same rule the form enforces: money is a whole number of new Syrian
    // pounds and strictly positive. NaN, infinities and decimals are rejected
    // here too so the inline table editor cannot write them straight to the
    // database.
    final newPrice = param!.newPrice;
    if (!newPrice.isFinite || newPrice <= 0) {
      return left(const ValidationFailure('Price must be greater than 0.'));
    }
    if (newPrice != newPrice.roundToDouble()) {
      return left(const ValidationFailure('Price must be a whole number.'));
    }

    return booksRepo.updateBook(
      param.bookId,
      {'price': newPrice},
    );
  }
}

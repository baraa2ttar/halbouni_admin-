import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';
import '../repos/categories_repo.dart';

class DeleteCategoryUseCase extends UseCase<void, String> {
  final CategoriesRepo categoriesRepo;

  DeleteCategoryUseCase(this.categoriesRepo);

  @override
  Future<Either<Failure, void>> call([String? param]) async {
    final countResult = await categoriesRepo.countProductsInCategory(param!);
    return countResult.fold(
      (failure) => left(failure),
      (count) async {
        if (count > 0) {
          return left(ServerFailure(
            'Cannot delete category with $count linked book(s)',
          ));
        }
        return categoriesRepo.deleteCategory(param);
      },
    );
  }
}

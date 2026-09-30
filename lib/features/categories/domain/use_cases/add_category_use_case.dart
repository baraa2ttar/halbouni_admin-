import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';
import '../repos/categories_repo.dart';

class AddCategoryUseCase extends UseCase<void, String> {
  final CategoriesRepo categoriesRepo;

  AddCategoryUseCase(this.categoriesRepo);

  @override
  Future<Either<Failure, void>> call([String? param]) async {
    return categoriesRepo.addCategory(param!);
  }
}

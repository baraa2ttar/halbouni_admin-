import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';
import '../entities/category_entity.dart';
import '../repos/categories_repo.dart';

class FetchCategoriesUseCase extends UseCase<List<CategoryEntity>, NoParam> {
  final CategoriesRepo categoriesRepo;

  FetchCategoriesUseCase(this.categoriesRepo);

  @override
  Future<Either<Failure, List<CategoryEntity>>> call([NoParam? param]) async {
    return categoriesRepo.fetchCategories();
  }
}

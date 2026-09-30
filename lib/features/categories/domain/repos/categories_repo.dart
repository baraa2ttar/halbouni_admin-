import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../entities/category_entity.dart';

abstract class CategoriesRepo {
  Future<Either<Failure, List<CategoryEntity>>> fetchCategories();

  Future<Either<Failure, void>> addCategory(String name);

  Future<Either<Failure, void>> updateCategory(String id, String name);

  Future<Either<Failure, void>> deleteCategory(String id);

  Future<Either<Failure, int>> countProductsInCategory(String categoryId);
}

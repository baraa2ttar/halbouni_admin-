import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';
import '../repos/categories_repo.dart';

class UpdateCategoryParams extends Equatable {
  final String id;
  final String name;

  const UpdateCategoryParams({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}

class UpdateCategoryUseCase extends UseCase<void, UpdateCategoryParams> {
  final CategoriesRepo categoriesRepo;

  UpdateCategoryUseCase(this.categoriesRepo);

  @override
  Future<Either<Failure, void>> call([UpdateCategoryParams? param]) async {
    return categoriesRepo.updateCategory(param!.id, param.name);
  }
}

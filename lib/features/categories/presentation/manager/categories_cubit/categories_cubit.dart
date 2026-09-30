import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../../domain/entities/category_entity.dart';
import '../../../domain/use_cases/add_category_use_case.dart';
import '../../../domain/use_cases/delete_category_use_case.dart';
import '../../../domain/use_cases/fetch_categories_use_case.dart';
import '../../../domain/use_cases/update_category_use_case.dart';

part 'categories_state.dart';

class CategoriesCubit extends Cubit<CategoriesState> {
  final FetchCategoriesUseCase fetchCategoriesUseCase;
  final AddCategoryUseCase addCategoryUseCase;
  final UpdateCategoryUseCase updateCategoryUseCase;
  final DeleteCategoryUseCase deleteCategoryUseCase;

  CategoriesCubit({
    required this.fetchCategoriesUseCase,
    required this.addCategoryUseCase,
    required this.updateCategoryUseCase,
    required this.deleteCategoryUseCase,
  }) : super(CategoriesInitial());

  Future<void> fetchCategories() async {
    emit(CategoriesLoading());
    final result = await fetchCategoriesUseCase();
    result.fold(
      (failure) => emit(CategoriesFailure(failure.message)),
      (categories) => emit(CategoriesLoaded(categories)),
    );
  }

  Future<void> addCategory(String name) async {
    emit(CategoriesLoading());
    final result = await addCategoryUseCase(name);
    result.fold(
      (failure) => emit(CategoriesFailure(failure.message)),
      (_) => fetchCategories(),
    );
  }

  Future<void> updateCategory(String id, String name) async {
    emit(CategoriesLoading());
    final result = await updateCategoryUseCase(
      UpdateCategoryParams(id: id, name: name),
    );
    result.fold(
      (failure) => emit(CategoriesFailure(failure.message)),
      (_) => fetchCategories(),
    );
  }

  Future<void> deleteCategory(String id) async {
    emit(CategoriesLoading());
    final result = await deleteCategoryUseCase(id);
    result.fold(
      (failure) => emit(CategoriesFailure(failure.message)),
      (_) => fetchCategories(),
    );
  }
}

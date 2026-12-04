import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/friendly_error.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/repos/categories_repo.dart';
import '../models/category_model.dart';

class CategoriesRepoImpl implements CategoriesRepo {
  final SupabaseClient _supabase;

  CategoriesRepoImpl({required SupabaseClient supabase}) : _supabase = supabase;

  @override
  Future<Either<Failure, List<CategoryEntity>>> fetchCategories() async {
    try {
      final data = await _supabase
          .from('categories')
          .select('id, name')
          .order('name', ascending: true);

      final categories = (data as List)
          .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return right(categories);
    } on PostgrestException catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    } catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    }
  }

  @override
  Future<Either<Failure, void>> addCategory(String name) async {
    try {
      await _supabase.from('categories').insert({'name': name});
      return right(null);
    } on PostgrestException catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    } catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    }
  }

  @override
  Future<Either<Failure, void>> updateCategory(String id, String name) async {
    try {
      await _supabase.from('categories').update({'name': name}).eq('id', id);
      return right(null);
    } on PostgrestException catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    } catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCategory(String id) async {
    try {
      await _supabase.from('categories').delete().eq('id', id);
      return right(null);
    } on PostgrestException catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    } catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    }
  }

  @override
  Future<Either<Failure, int>> countProductsInCategory(String categoryId) async {
    try {
      final data = await _supabase
          .from('products')
          .select('id')
          .eq('category_id', categoryId);
      return right((data as List).length);
    } on PostgrestException catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    } catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    }
  }
}

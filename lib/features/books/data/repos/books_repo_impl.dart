import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/entities/paged_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/errors/friendly_error.dart';
import '../../domain/entities/book_entity.dart';
import '../../domain/repos/books_repo.dart';
import '../models/book_model.dart';

class BooksRepoImpl implements BooksRepo {
  final SupabaseClient _supabase;

  BooksRepoImpl({required SupabaseClient supabase}) : _supabase = supabase;

  static const _selectQuery = '*, categories(name), book_details(*)';

  /// `book_details` is keyed by `product_id` (its primary key), which is also
  /// the `products.id` it hangs off — so the join is a plain nested select and
  /// the two always line up.
  static const _productIdColumn = 'product_id';

  @override
  Future<Either<Failure, PagedResult<BookEntity>>> fetchBooks(
    BookQuery query,
  ) async {
    try {
      final offset = (query.page - 1) * query.pageSize;

      // `count:` as a named param on .select() is the old (pre-v2) API and
      // no longer exists. Filters (.eq/.ilike) only exist on
      // PostgrestFilterBuilder; .order()/.range() return
      // PostgrestTransformBuilder, which drops them — so filters must be
      // applied first, with .count() chained last (it's defined on
      // PostgrestTransformBuilder too, so it works after order/range).
      var builder = _supabase.from('products').select(_selectQuery);

      if (!query.includeArchived) {
        builder = builder.eq('is_active', true);
      }
      if (query.hasSearch) {
        builder = builder.ilike('name', '%${query.search!.trim()}%');
      }

      final response = await builder
          .order('created_at', ascending: false)
          .range(offset, offset + query.pageSize - 1)
          .count(CountOption.exact);

      final books = response.data
          .map((row) => BookModel.fromJson(row))
          .toList(growable: false);

      return right(
        PagedResult(
          items: books,
          page: query.page,
          pageSize: query.pageSize,
          totalCount: response.count,
        ),
      );
    } on PostgrestException catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    } catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    }
  }

  @override
  Future<Either<Failure, BookEntity>> fetchBookById(String id) async {
    try {
      final data = await _supabase
          .from('products')
          .select(_selectQuery)
          .eq('id', id)
          .single();
      return right(BookModel.fromJson(data));
    } on PostgrestException catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    } catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    }
  }

  @override
  Future<Either<Failure, void>> addBook(BookEntity book) async {
    try {
      final product = await _supabase.from('products').insert({
        'name': book.name,
        'description': book.description,
        'price': book.price,
        'image_url': book.imageUrl,
        'category_id': book.categoryId,
        'is_featured': book.isFeatured,
        'stock_quantity': book.stockQuantity,
        'is_active': book.isActive,
      }).select('id').single();

      final productId = product['id'] as String;

      if (book.author != null ||
          book.isbn != null ||
          book.publisher != null ||
          book.pageCount != null ||
          book.previewLink != null) {
        await _supabase.from('book_details').insert({
          _productIdColumn: productId,
          if (book.author != null) 'author': book.author,
          if (book.isbn != null) 'isbn': book.isbn,
          if (book.publisher != null) 'publisher': book.publisher,
          if (book.pageCount != null) 'page_count': book.pageCount,
          if (book.previewLink != null) 'preview_link': book.previewLink,
        });
      }

      return right(null);
    } on PostgrestException catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    } catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    }
  }

  @override
  Future<Either<Failure, void>> updateBook(
    String id,
    Map<String, dynamic> updates,
  ) async {
    try {
      final productUpdates = <String, dynamic>{};
      final detailUpdates = <String, dynamic>{};

      const productFields = {
        'name',
        'description',
        'price',
        'image_url',
        'category_id',
        'is_featured',
        'stock_quantity',
      };

      const detailFields = {
        'author',
        'isbn',
        'publisher',
        'page_count',
        'preview_link',
      };

      for (final entry in updates.entries) {
        if (productFields.contains(entry.key)) {
          productUpdates[entry.key] = entry.value;
        } else if (detailFields.contains(entry.key)) {
          detailUpdates[entry.key] = entry.value;
        }
      }

      if (productUpdates.isNotEmpty) {
        await _supabase.from('products').update(productUpdates).eq('id', id);
      }

      if (detailUpdates.isNotEmpty) {
        // `product_id` is the primary key of `book_details`, so this upsert
        // both creates a missing row and updates an existing one. The old code
        // probed with `.select('id')`, which is not a column on that table and
        // always errored out, so detail edits never saved.
        await _supabase
            .from('book_details')
            .upsert({_productIdColumn: id, ...detailUpdates},
                onConflict: _productIdColumn);
      }

      return right(null);
    } on PostgrestException catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    } catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    }
  }

  @override
  Future<Either<Failure, void>> setBookActive(String id, bool isActive) async {
    try {
      await _supabase.from('products').update({'is_active': isActive}).eq('id', id);
      return right(null);
    } on PostgrestException catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    } catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    }
  }
}

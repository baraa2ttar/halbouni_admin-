import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/entities/paged_result.dart';
import '../../../../core/errors/failure.dart';
import '../entities/book_entity.dart';

/// Parameters for a books listing query.
class BookQuery extends Equatable {
  final String? search;

  /// 1-based page number.
  final int page;
  final int pageSize;

  /// When false (the default) archived books are hidden. Soft-deleted books
  /// are still fully present in the database, they just have
  /// `is_active = false`.
  final bool includeArchived;

  const BookQuery({
    this.search,
    this.page = 1,
    this.pageSize = PagedResult.defaultPageSize,
    this.includeArchived = false,
  })  : assert(page >= 1, 'page is 1-based'),
        assert(pageSize > 0, 'pageSize must be positive');

  bool get hasSearch => search != null && search!.trim().isNotEmpty;

  BookQuery copyWith({
    String? search,
    bool clearSearch = false,
    int? page,
    int? pageSize,
    bool? includeArchived,
  }) {
    return BookQuery(
      search: clearSearch ? null : (search ?? this.search),
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
      includeArchived: includeArchived ?? this.includeArchived,
    );
  }

  @override
  List<Object?> get props => [search, page, pageSize, includeArchived];
}

abstract class BooksRepo {
  Future<Either<Failure, PagedResult<BookEntity>>> fetchBooks(BookQuery query);

  Future<Either<Failure, BookEntity>> fetchBookById(String id);

  Future<Either<Failure, void>> addBook(BookEntity book);

  Future<Either<Failure, void>> updateBook(String id, Map<String, dynamic> updates);

  /// Archives (`is_active = false`) or restores (`is_active = true`) a book.
  ///
  /// There is intentionally no hard delete: `order_items.product_id` has a
  /// foreign key to `products`, so any book that was ever ordered cannot be
  /// deleted, and un-ordered books must not be either because that would
  /// rewrite history.
  Future<Either<Failure, void>> setBookActive(String id, bool isActive);
}

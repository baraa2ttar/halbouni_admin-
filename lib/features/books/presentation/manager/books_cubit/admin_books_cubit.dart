import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:meta/meta.dart';

import '../../../../../core/entities/paged_result.dart';
import '../../../../../core/errors/failure.dart';
import '../../../domain/entities/book_entity.dart';
import '../../../domain/repos/books_repo.dart';
import '../../../domain/use_cases/add_book_use_case.dart';
import '../../../domain/use_cases/fetch_book_by_id_use_case.dart';
import '../../../domain/use_cases/fetch_books_use_case.dart';
import '../../../domain/use_cases/set_book_active_use_case.dart';
import '../../../domain/use_cases/update_book_use_case.dart';
import '../../../domain/use_cases/update_price_use_case.dart';

part 'admin_books_state.dart';

class AdminBooksCubit extends Cubit<AdminBooksState> {
  final FetchBooksUseCase fetchBooksUseCase;
  final FetchBookByIdUseCase fetchBookByIdUseCase;
  final AddBookUseCase addBookUseCase;
  final UpdateBookUseCase updateBookUseCase;
  final UpdatePriceUseCase updatePriceUseCase;
  final SetBookActiveUseCase setBookActiveUseCase;

  AdminBooksCubit({
    required this.fetchBooksUseCase,
    required this.fetchBookByIdUseCase,
    required this.addBookUseCase,
    required this.updateBookUseCase,
    required this.updatePriceUseCase,
    required this.setBookActiveUseCase,
  }) : super(AdminBooksInitial());

  BookQuery _query = const BookQuery(includeArchived: true);

  /// The last page that loaded successfully, so a failed mutation can restore
  /// the list it was triggered from.
  PagedResult<BookEntity>? _lastGoodPage;

  // Same mismatch as OrdersCubit.fetchOrders: named parameter declared, but
  // called positionally everywhere below.
  Future<void> fetchBooks([BookQuery? query]) async {
    if (query != null) _query = query;
    emit(AdminBooksLoading());
    final result = await fetchBooksUseCase(_query);
    result.fold(
      (failure) => emit(AdminBooksFailure(failure.message)),
      (page) {
        _lastGoodPage = page;
        emit(_loaded(page));
      },
    );
  }

  AdminBooksLoaded _loaded(PagedResult<BookEntity> page) => AdminBooksLoaded(
        page,
        searchQuery: _query.search ?? '',
        includeArchived: _query.includeArchived,
      );

  /// Any filter/search/page-size change resets to page 1, otherwise you land on
  /// an out-of-range page and see an empty table.
  Future<void> search(String term) => fetchBooks(
        _query.copyWith(
          search: term,
          clearSearch: term.trim().isEmpty,
          page: 1,
        ),
      );

  Future<void> setPage(int page) => fetchBooks(_query.copyWith(page: page));

  Future<void> setPageSize(int pageSize) =>
      fetchBooks(_query.copyWith(page: 1, pageSize: pageSize));

  Future<void> setIncludeArchived(bool includeArchived) =>
      fetchBooks(_query.copyWith(page: 1, includeArchived: includeArchived));

  Future<void> fetchBookById(String id) async {
    emit(AdminBookDetailLoading());
    final result = await fetchBookByIdUseCase(id);
    result.fold(
      (failure) => emit(AdminBooksFailure(failure.message)),
      (book) => emit(AdminBookDetailLoaded(book)),
    );
  }

  Future<bool> addBook(BookEntity book) async {
    emit(AdminBooksLoading());
    final result = await addBookUseCase(book);
    return result.fold(
      (failure) {
        emit(AdminBooksFailure(failure.message));
        return false;
      },
      (_) {
        fetchBooks();
        return true;
      },
    );
  }

  Future<bool> updateBook(String id, BookEntity book) async {
    emit(AdminBooksLoading());
    final result = await updateBookUseCase(UpdateBookParams(id: id, book: book));
    return result.fold(
      (failure) {
        emit(AdminBooksFailure(failure.message));
        return false;
      },
      (_) {
        fetchBooks();
        return true;
      },
    );
  }

  /// Runs a mutation and reloads the current page.
  ///
  /// On failure the previously loaded page is re-emitted alongside the error
  /// message, so the table stays on screen and the error surfaces as a
  /// snackbar rather than replacing the list with an error view.
  Future<void> _mutate(Future<Either<Failure, void>> Function() action) async {
    final fallback = _lastGoodPage;
    if (fallback != null) emit(_loaded(fallback));

    final result = await action();
    result.fold(
      (failure) {
        final page = fallback;
        emit(page == null
            ? AdminBooksFailure(failure.message)
            : AdminBooksActionFailure(
                failure.message,
                page: page,
                searchQuery: _query.search ?? '',
                includeArchived: _query.includeArchived,
              ));
      },
      (_) => fetchBooks(),
    );
  }

  Future<void> updatePrice(String bookId, double newPrice) {
    return _mutate(
      () => updatePriceUseCase(
        UpdatePriceParams(bookId: bookId, newPrice: newPrice),
      ),
    );
  }

  /// Soft delete: flips `products.is_active` instead of removing the row.
  Future<void> setBookActive(String bookId, bool isActive) {
    return _mutate(
      () => setBookActiveUseCase(
        SetBookActiveParams(bookId: bookId, isActive: isActive),
      ),
    );
  }
}

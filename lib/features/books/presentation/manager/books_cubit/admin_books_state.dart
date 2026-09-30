part of 'admin_books_cubit.dart';

@immutable
sealed class AdminBooksState {}

final class AdminBooksInitial extends AdminBooksState {}

final class AdminBooksLoading extends AdminBooksState {}

/// A successfully loaded page of books.
///
/// [page] is the full pagination context, not just the rows, so the view can
/// render the pager and the "showing X-Y of Z" label without re-deriving it.
final class AdminBooksLoaded extends AdminBooksState {
  final PagedResult<BookEntity> page;
  final String searchQuery;
  final bool includeArchived;

  AdminBooksLoaded(
    this.page, {
    this.searchQuery = '',
    this.includeArchived = false,
  });

  List<BookEntity> get books => page.items;
}

final class AdminBookDetailLoading extends AdminBooksState {}

final class AdminBookDetailLoaded extends AdminBooksState {
  final BookEntity book;
  AdminBookDetailLoaded(this.book);
}

/// The book list itself could not be loaded.
final class AdminBooksFailure extends AdminBooksState {
  final String message;
  AdminBooksFailure(this.message);
}

/// A mutation (price edit, archive, restore) was rejected.
///
/// This is deliberately a separate state from [AdminBooksFailure]: the list is
/// still valid, so the table stays on screen and the error is shown as a
/// snackbar instead of replacing the whole page with an error view.
final class AdminBooksActionFailure extends AdminBooksState {
  final String message;
  final PagedResult<BookEntity> page;
  final String searchQuery;
  final bool includeArchived;

  AdminBooksActionFailure(
    this.message, {
    required this.page,
    this.searchQuery = '',
    this.includeArchived = false,
  });
}

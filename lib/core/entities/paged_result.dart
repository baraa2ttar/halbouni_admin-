import 'package:equatable/equatable.dart';

/// A single page of results plus the total row count reported by Postgres.
///
/// The total is what makes the UI honest: Supabase/PostgREST caps a single
/// response at 1000 rows by default, so "length of the returned list" is not
/// a reliable total. Every paginated repo method returns this instead of a
/// bare list.
class PagedResult<T> extends Equatable {
  final List<T> items;
  final int page;
  final int pageSize;
  final int totalCount;

  const PagedResult({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalCount,
  });

  const PagedResult.empty()
      : items = const [],
        page = 1,
        pageSize = defaultPageSize,
        totalCount = 0;

  static const int defaultPageSize = 20;
  static const List<int> pageSizeOptions = [10, 20, 50, 100];

  int get totalPages {
    if (pageSize <= 0) return 1;
    return ((totalCount + pageSize - 1) ~/ pageSize).clamp(1, 1 << 31);
  }

  bool get hasPrevious => page > 1;

  bool get hasNext => page < totalPages;

  /// 1-based index of the first item on this page (0 when the page is empty).
  int get firstItemIndex => totalCount == 0 ? 0 : (page - 1) * pageSize + 1;

  /// 1-based index of the last item on this page.
  int get lastItemIndex {
    if (items.isEmpty) return 0;
    return firstItemIndex + items.length - 1;
  }

  @override
  List<Object?> get props => [items, page, pageSize, totalCount];
}

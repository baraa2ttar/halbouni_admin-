import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/entities/paged_result.dart';
import '../../../domain/entities/order_entity.dart';
import '../../../domain/repos/orders_repo.dart';
import '../../../domain/use_cases/export_orders_csv_use_case.dart';
import '../../../domain/use_cases/fetch_orders_use_case.dart';
import '../../../domain/use_cases/update_order_status_use_case.dart';

part 'orders_state.dart';

class OrdersCubit extends Cubit<OrdersState> {
  final FetchOrdersUseCase fetchOrdersUseCase;
  final UpdateOrderStatusUseCase updateOrderStatusUseCase;
  final ExportOrdersCsvUseCase exportOrdersCsvUseCase;

  OrdersCubit({
    required this.fetchOrdersUseCase,
    required this.updateOrderStatusUseCase,
    required this.exportOrdersCsvUseCase,
  }) : super(OrdersInitial());

  OrderFilters _filters = const OrderFilters();

  // Was declared with a named parameter ({OrderFilters? filters}) but every
  // call site below passes it positionally (fetchOrders(_filters.copyWith(
  // ...))) — that mismatch, not the UseCase base class, was the actual
  // cause of the "too many positional arguments" errors here.
  Future<void> fetchOrders([OrderFilters? filters]) async {
    if (filters != null) _filters = filters;
    emit(OrdersLoading());
    final result = await fetchOrdersUseCase(_filters);
    result.fold(
      (failure) => emit(OrdersFailure(failure.message)),
      (page) => emit(OrdersLoaded(page, filters: _filters)),
    );
  }

  /// Filter and page-size changes rewind to page 1 so the pager cannot end up
  /// pointing past the end of the result set.
  Future<void> setStatusFilter(String? status) => fetchOrders(
        _filters.copyWith(
          status: status,
          clearStatus: status == null,
          page: 1,
        ),
      );

  Future<void> setDateRange(DateTime? start, DateTime? end) => fetchOrders(
        start == null || end == null
            ? _filters.copyWith(clearDates: true, page: 1)
            : _filters.copyWith(startDate: start, endDate: end, page: 1),
      );

  Future<void> clearFilters() => fetchOrders(const OrderFilters());

  Future<void> setPage(int page) => fetchOrders(_filters.copyWith(page: page));

  Future<void> setPageSize(int pageSize) =>
      fetchOrders(_filters.copyWith(page: 1, pageSize: pageSize));

  /// Asks the `update_order_status` RPC to move the order, then reloads.
  ///
  /// An illegal transition (e.g. `pending -> refunded`) makes the RPC raise;
  /// that error text is surfaced verbatim and the current page is restored.
  Future<void> updateStatus(String orderId, String status) async {
    final previous = _currentPage;
    if (previous != null) {
      emit(OrdersLoaded(previous, filters: _filters));
    }

    final result = await updateOrderStatusUseCase(
      UpdateOrderStatusParams(orderId: orderId, status: status),
    );

    result.fold(
      (failure) {
        emit(previous == null
            ? OrdersFailure(failure.message)
            : OrdersActionFailure(
                failure.message,
                page: previous,
                filters: _filters,
              ));
      },
      (_) => fetchOrders(),
    );
  }

  PagedResult<OrderEntity>? get _currentPage => switch (state) {
        OrdersLoaded(:final page) => page,
        OrdersActionFailure(:final page) => page,
        _ => null,
      };

  /// Exports the page currently on screen. Kept bounded like the list itself —
  /// a full-table dump would blow past the 1000-row response cap.
  Future<String?> exportCsv() async {
    final page = _currentPage;
    if (page == null) return null;

    final result = await exportOrdersCsvUseCase(page.items);
    return result.fold(
      (failure) {
        emit(OrdersActionFailure(
          failure.message,
          page: page,
          filters: _filters,
        ));
        return null;
      },
      (csv) => csv,
    );
  }
}

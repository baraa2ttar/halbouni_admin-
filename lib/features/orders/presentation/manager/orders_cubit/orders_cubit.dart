import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:meta/meta.dart';

import '../../../../../core/entities/paged_result.dart';
import '../../../domain/entities/order_entity.dart';
import '../../../domain/order_status.dart';
import '../../../domain/repos/orders_repo.dart';
import '../../../domain/use_cases/export_orders_csv_use_case.dart';
import '../../../domain/use_cases/fetch_allowed_order_transitions_use_case.dart';
import '../../../domain/use_cases/fetch_orders_use_case.dart';
import '../../../domain/use_cases/update_order_status_use_case.dart';

part 'orders_state.dart';

class OrdersCubit extends Cubit<OrdersState> {
  final FetchOrdersUseCase fetchOrdersUseCase;
  final FetchAllowedOrderTransitionsUseCase fetchAllowedTransitionsUseCase;
  final UpdateOrderStatusUseCase updateOrderStatusUseCase;
  final ExportOrdersCsvUseCase exportOrdersCsvUseCase;

  OrdersCubit({
    required this.fetchOrdersUseCase,
    required this.fetchAllowedTransitionsUseCase,
    required this.updateOrderStatusUseCase,
    required this.exportOrdersCsvUseCase,
  }) : super(OrdersInitial());

  OrderFilters _filters = const OrderFilters();

  Future<void> fetchOrders([OrderFilters? filters]) async {
    if (filters != null) _filters = filters;
    await _loadPage(_filters);
  }

  Future<void> _loadPage(
    OrderFilters filters, {
    String? feedbackMessage,
    bool feedbackIsError = false,
  }) async {
    emit(OrdersLoading());
    final result = await fetchOrdersUseCase(filters);
    switch (result) {
      case Left(value: final failure):
        emit(OrdersFailure(failure.message));
      case Right(value: final page):
        final transitions = await _loadTransitions(page.items);
        emit(
          OrdersLoaded(
            page,
            filters: filters,
            transitionsByStatus: transitions,
            feedbackMessage: feedbackMessage,
            feedbackIsError: feedbackIsError,
          ),
        );
    }
  }

  Future<Map<String, List<String>>> _loadTransitions(
    List<OrderEntity> orders,
  ) async {
    final statuses = orders.map((order) => order.status).toSet();
    if (statuses.isEmpty) return const {};

    final entries = await Future.wait(
      statuses.map((status) async {
        final result = await fetchAllowedTransitionsUseCase(status);
        return MapEntry(
          status,
          result.fold((_) => const <String>[], (targets) => targets),
        );
      }),
    );
    return Map<String, List<String>>.fromEntries(entries);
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

  /// Asks the `update_order_status` RPC to move the order, then reloads the
  /// page so status, stock and transitions all come back from the server.
  ///
  /// The server's rejection is replaced with a stable admin-facing message;
  /// raw Postgres text is never shown.
  Future<void> updateStatus(String orderId, String status) async {
    final loaded = state;
    if (loaded is OrdersLoaded) {
      emit(
        OrdersLoaded(
          loaded.page,
          filters: loaded.filters,
          transitionsByStatus: loaded.transitionsByStatus,
          isUpdating: true,
        ),
      );
    }

    final result = await updateOrderStatusUseCase(
      UpdateOrderStatusParams(orderId: orderId, status: status),
    );

    switch (result) {
      case Left():
        await _loadPage(
          _filters,
          feedbackMessage: statusChangeNotAllowedMessage,
          feedbackIsError: true,
        );
      case Right():
        await _loadPage(
          _filters,
          feedbackMessage: 'Order moved to ${orderStatusLabel(status)}.',
        );
    }
  }

  PagedResult<OrderEntity>? get _currentPage => switch (state) {
        OrdersLoaded(:final page) => page,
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
        final loaded = state;
        if (loaded is OrdersLoaded) {
          emit(
            OrdersLoaded(
              loaded.page,
              filters: loaded.filters,
              transitionsByStatus: loaded.transitionsByStatus,
              feedbackMessage: failure.message,
              feedbackIsError: true,
            ),
          );
        } else {
          emit(OrdersFailure(failure.message));
        }
        return null;
      },
      (csv) => csv,
    );
  }
}

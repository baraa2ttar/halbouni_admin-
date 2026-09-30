part of 'orders_cubit.dart';

@immutable
sealed class OrdersState {}

final class OrdersInitial extends OrdersState {}

final class OrdersLoading extends OrdersState {}

/// A successfully loaded page of orders.
final class OrdersLoaded extends OrdersState {
  final PagedResult<OrderEntity> page;
  final OrderFilters filters;

  OrdersLoaded(this.page, {required this.filters});

  List<OrderEntity> get orders => page.items;
}

/// The order list itself could not be loaded.
final class OrdersFailure extends OrdersState {
  final String message;
  OrdersFailure(this.message);
}

/// A status change was rejected by the `update_order_status` RPC.
///
/// Kept separate from [OrdersFailure] on purpose: the page on screen is still
/// valid, and the interesting part of this state is [message], which carries
/// the error Postgres raised for the illegal transition. The view shows it as a
/// snackbar instead of throwing the list away.
final class OrdersActionFailure extends OrdersState {
  final String message;
  final PagedResult<OrderEntity> page;
  final OrderFilters filters;

  OrdersActionFailure(
    this.message, {
    required this.page,
    required this.filters,
  });
}

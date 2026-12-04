part of 'orders_cubit.dart';

@immutable
sealed class OrdersState {}

final class OrdersInitial extends OrdersState {}

final class OrdersLoading extends OrdersState {}

/// A successfully loaded page of orders plus the server-provided transitions
/// for every status present on the page.
final class OrdersLoaded extends OrdersState {
  final PagedResult<OrderEntity> page;
  final OrderFilters filters;
  final Map<String, List<String>> transitionsByStatus;
  final bool isUpdating;
  final String? feedbackMessage;
  final bool feedbackIsError;

  OrdersLoaded(
    this.page, {
    required this.filters,
    this.transitionsByStatus = const {},
    this.isUpdating = false,
    this.feedbackMessage,
    this.feedbackIsError = false,
  });

  List<OrderEntity> get orders => page.items;

  List<String> targetsFor(String status) =>
      transitionsByStatus[status] ?? const [];
}

/// The order list itself could not be loaded.
final class OrdersFailure extends OrdersState {
  final String message;
  OrdersFailure(this.message);
}

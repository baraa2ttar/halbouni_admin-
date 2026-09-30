part of 'order_detail_cubit.dart';

@immutable
sealed class OrderDetailState {}

final class OrderDetailInitial extends OrderDetailState {}

final class OrderDetailLoading extends OrderDetailState {}

final class OrderDetailLoaded extends OrderDetailState {
  final OrderDetailEntity detail;
  final bool isUpdating;

  const OrderDetailLoaded(this.detail, {this.isUpdating = false});
}

final class OrderDetailFailure extends OrderDetailState {
  final String message;
  OrderDetailFailure(this.message);
}

/// The status change was rejected by the RPC; [message] is the error Postgres
/// raised (e.g. an illegal `pending -> refunded` jump).
final class OrderDetailActionFailure extends OrderDetailState {
  final String message;
  final OrderDetailEntity detail;

  const OrderDetailActionFailure(this.message, {required this.detail});
}

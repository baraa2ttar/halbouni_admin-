part of 'order_detail_cubit.dart';

@immutable
sealed class OrderDetailState {
  const OrderDetailState();
}

final class OrderDetailInitial extends OrderDetailState {}

final class OrderDetailLoading extends OrderDetailState {}

final class OrderDetailLoaded extends OrderDetailState {
  final OrderDetailEntity detail;
  final List<String> allowedTransitions;
  final bool isUpdating;
  final String? feedbackMessage;
  final bool feedbackIsError;

  const OrderDetailLoaded(
    this.detail, {
    this.allowedTransitions = const [],
    this.isUpdating = false,
    this.feedbackMessage,
    this.feedbackIsError = false,
  });
}

final class OrderDetailFailure extends OrderDetailState {
  final String message;
  const OrderDetailFailure(this.message);
}

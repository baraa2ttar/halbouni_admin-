import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:meta/meta.dart';

import '../../../domain/entities/order_detail_entity.dart';
import '../../../domain/order_status.dart';
import '../../../domain/use_cases/fetch_allowed_order_transitions_use_case.dart';
import '../../../domain/use_cases/fetch_order_detail_use_case.dart';
import '../../../domain/use_cases/update_order_status_use_case.dart';

part 'order_detail_state.dart';

class OrderDetailCubit extends Cubit<OrderDetailState> {
  final FetchOrderDetailUseCase fetchOrderDetailUseCase;
  final FetchAllowedOrderTransitionsUseCase fetchAllowedTransitionsUseCase;
  final UpdateOrderStatusUseCase updateOrderStatusUseCase;

  OrderDetailCubit({
    required this.fetchOrderDetailUseCase,
    required this.fetchAllowedTransitionsUseCase,
    required this.updateOrderStatusUseCase,
  }) : super(OrderDetailInitial());

  Future<void> fetch(String orderId) async {
    emit(OrderDetailLoading());
    final result = await fetchOrderDetailUseCase(orderId);
    switch (result) {
      case Left(value: final failure):
        emit(OrderDetailFailure(failure.message));
      case Right(value: final detail):
        final targets = await _targetsFor(detail.order.status);
        emit(
          OrderDetailLoaded(
            detail,
            allowedTransitions: targets,
          ),
        );
    }
  }

  Future<List<String>> _targetsFor(String status) async {
    final result = await fetchAllowedTransitionsUseCase(status);
    return result.fold((_) => const <String>[], (targets) => targets);
  }

  /// Pushes the transition through `update_order_status`, then re-reads the
  /// order so the new status, stock and totals come from the database.
  Future<void> updateStatus(String status) async {
    final loaded = state;
    if (loaded is! OrderDetailLoaded) return;

    emit(
      OrderDetailLoaded(
        loaded.detail,
        allowedTransitions: loaded.allowedTransitions,
        isUpdating: true,
      ),
    );

    final result = await updateOrderStatusUseCase(
      UpdateOrderStatusParams(orderId: loaded.detail.order.id, status: status),
    );

    switch (result) {
      case Left():
        await _reload(
          loaded.detail.order.id,
          feedbackMessage: statusChangeNotAllowedMessage,
          feedbackIsError: true,
        );
      case Right():
        await _reload(
          loaded.detail.order.id,
          feedbackMessage: 'Order moved to ${orderStatusLabel(status)}.',
        );
    }
  }

  Future<void> _reload(
    String orderId, {
    required String feedbackMessage,
    bool feedbackIsError = false,
  }) async {
    final result = await fetchOrderDetailUseCase(orderId);
    switch (result) {
      case Left(value: final failure):
        emit(OrderDetailFailure(failure.message));
      case Right(value: final detail):
        final targets = await _targetsFor(detail.order.status);
        emit(
          OrderDetailLoaded(
            detail,
            allowedTransitions: targets,
            feedbackMessage: feedbackMessage,
            feedbackIsError: feedbackIsError,
          ),
        );
    }
  }
}

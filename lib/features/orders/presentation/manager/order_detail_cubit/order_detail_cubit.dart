import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../../domain/entities/order_detail_entity.dart';
import '../../../domain/use_cases/fetch_order_detail_use_case.dart';
import '../../../domain/use_cases/update_order_status_use_case.dart';

part 'order_detail_state.dart';

class OrderDetailCubit extends Cubit<OrderDetailState> {
  final FetchOrderDetailUseCase fetchOrderDetailUseCase;
  final UpdateOrderStatusUseCase updateOrderStatusUseCase;

  OrderDetailCubit({
    required this.fetchOrderDetailUseCase,
    required this.updateOrderStatusUseCase,
  }) : super(OrderDetailInitial());

  String _orderId = '';

  Future<void> fetch(String orderId) async {
    _orderId = orderId;
    emit(OrderDetailLoading());
    final result = await fetchOrderDetailUseCase(orderId);
    result.fold(
      (failure) => emit(OrderDetailFailure(failure.message)),
      (detail) => emit(OrderDetailLoaded(detail)),
    );
  }

  /// Pushes the transition through `update_order_status`, then re-reads the
  /// order so the new status, stock and totals come from the database.
  ///
  /// When the RPC refuses the transition the detail stays on screen and the
  /// error is emitted as [OrderDetailActionFailure] for the view to surface.
  Future<void> updateStatus(String status) async {
    final loaded = state;
    if (loaded is! OrderDetailLoaded) return;

    emit(OrderDetailLoaded(loaded.detail, isUpdating: true));

    final result = await updateOrderStatusUseCase(
      UpdateOrderStatusParams(orderId: loaded.detail.order.id, status: status),
    );

    result.fold(
      (failure) => emit(
        OrderDetailActionFailure(
          failure.message,
          detail: loaded.detail,
        ),
      ),
      (_) => fetch(loaded.detail.order.id),
    );
  }
}

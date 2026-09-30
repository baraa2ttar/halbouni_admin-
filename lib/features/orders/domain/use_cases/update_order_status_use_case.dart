import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';
import '../repos/orders_repo.dart';

class UpdateOrderStatusParams extends Equatable {
  final String orderId;
  final String status;

  const UpdateOrderStatusParams({
    required this.orderId,
    required this.status,
  });

  @override
  List<Object?> get props => [orderId, status];
}

/// Delegates to the `update_order_status` RPC.
///
/// The transition graph is enforced by Postgres, so this layer deliberately
/// does not pre-validate it — a rejection must come back as the server's own
/// error text so the admin sees exactly why the change was refused.
class UpdateOrderStatusUseCase extends UseCase<void, UpdateOrderStatusParams> {
  final OrdersRepo ordersRepo;

  UpdateOrderStatusUseCase(this.ordersRepo);

  @override
  Future<Either<Failure, void>> call([UpdateOrderStatusParams? param]) async {
    return ordersRepo.updateOrderStatus(param!.orderId, param.status);
  }
}

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';
import '../entities/order_detail_entity.dart';
import '../repos/orders_repo.dart';

class FetchOrderDetailUseCase
    extends UseCase<OrderDetailEntity, String> {
  final OrdersRepo ordersRepo;

  FetchOrderDetailUseCase(this.ordersRepo);

  @override
  Future<Either<Failure, OrderDetailEntity>> call([String? param]) async {
    return ordersRepo.fetchOrderDetail(param!);
  }
}

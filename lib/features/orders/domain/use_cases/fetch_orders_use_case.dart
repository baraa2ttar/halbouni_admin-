import 'package:dartz/dartz.dart';

import '../../../../core/entities/paged_result.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';
import '../entities/order_entity.dart';
import '../repos/orders_repo.dart';

class FetchOrdersUseCase extends UseCase<PagedResult<OrderEntity>, OrderFilters> {
  final OrdersRepo ordersRepo;

  FetchOrdersUseCase(this.ordersRepo);

  @override
  Future<Either<Failure, PagedResult<OrderEntity>>> call([
    OrderFilters? param,
  ]) async {
    return ordersRepo.fetchOrders(param ?? const OrderFilters());
  }
}

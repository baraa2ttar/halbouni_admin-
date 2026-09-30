import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';
import '../entities/order_entity.dart';
import '../repos/orders_repo.dart';

class ExportOrdersCsvUseCase extends UseCase<String, List<OrderEntity>> {
  final OrdersRepo ordersRepo;

  ExportOrdersCsvUseCase(this.ordersRepo);

  @override
  Future<Either<Failure, String>> call([List<OrderEntity>? param]) async {
    return ordersRepo.exportOrdersCsv(param ?? []);
  }
}

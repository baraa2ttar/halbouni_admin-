import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';
import '../repos/orders_repo.dart';

class FetchAllowedOrderTransitionsUseCase
    extends UseCase<List<String>, String> {
  final OrdersRepo ordersRepo;

  FetchAllowedOrderTransitionsUseCase(this.ordersRepo);

  @override
  Future<Either<Failure, List<String>>> call([String? param]) async {
    return ordersRepo.fetchAllowedTransitions(param ?? '');
  }
}

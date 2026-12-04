import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';
import '../repos/settings_repo.dart';

class FetchDeliveryFeeUseCase extends UseCase<int, NoParam> {
  final SettingsRepo settingsRepo;

  FetchDeliveryFeeUseCase(this.settingsRepo);

  @override
  Future<Either<Failure, int>> call([NoParam? param]) {
    return settingsRepo.fetchDeliveryFee();
  }
}

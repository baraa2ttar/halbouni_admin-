import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';
import '../repos/settings_repo.dart';

class SetDeliveryFeeUseCase extends UseCase<void, int> {
  final SettingsRepo settingsRepo;

  SetDeliveryFeeUseCase(this.settingsRepo);

  @override
  Future<Either<Failure, void>> call([int? param]) {
    final fee = param;
    if (fee == null || fee < 0) {
      return Future.value(
        left(const ValidationFailure(
          'Delivery fee must be a whole number of 0 or more.',
        )),
      );
    }
    return settingsRepo.setDeliveryFee(fee);
  }
}

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';

abstract class SettingsRepo {
  /// Reads the store-wide delivery fee through `get_delivery_fee`.
  Future<Either<Failure, int>> fetchDeliveryFee();

  /// Updates the delivery fee through `set_delivery_fee`; admin-only on the
  /// server. The value is a whole number of new Syrian pounds.
  Future<Either<Failure, void>> setDeliveryFee(int newFee);
}

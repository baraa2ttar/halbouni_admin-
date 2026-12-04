import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/errors/friendly_error.dart';
import '../../domain/repos/settings_repo.dart';

class SettingsRepoImpl implements SettingsRepo {
  final SupabaseClient _supabase;

  SettingsRepoImpl({required SupabaseClient supabase}) : _supabase = supabase;

  @override
  Future<Either<Failure, int>> fetchDeliveryFee() async {
    try {
      final result = await _supabase.rpc('get_delivery_fee');
      return right(_asInt(result));
    } on PostgrestException catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    } catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    }
  }

  @override
  Future<Either<Failure, void>> setDeliveryFee(int newFee) async {
    try {
      await _supabase.rpc(
        'set_delivery_fee',
        params: {'new_fee': newFee},
      );
      return right(null);
    } on PostgrestException catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    } catch (e) {
      return left(ServerFailure(FriendlyErrors.from(e)));
    }
  }

  int _asInt(Object? value) {
    if (value is num) return value.round();
    return int.tryParse(value?.toString() ?? '') ??
        double.tryParse(value?.toString() ?? '')?.round() ??
        0;
  }
}

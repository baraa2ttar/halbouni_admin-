import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../../domain/use_cases/fetch_delivery_fee_use_case.dart';
import '../../../domain/use_cases/set_delivery_fee_use_case.dart';

part 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  final FetchDeliveryFeeUseCase fetchDeliveryFeeUseCase;
  final SetDeliveryFeeUseCase setDeliveryFeeUseCase;

  SettingsCubit({
    required this.fetchDeliveryFeeUseCase,
    required this.setDeliveryFeeUseCase,
  }) : super(SettingsInitial());

  Future<void> load() async {
    emit(SettingsLoading());
    final result = await fetchDeliveryFeeUseCase();
    result.fold(
      (failure) => emit(SettingsFailure(failure.message)),
      (fee) => emit(SettingsLoaded(fee)),
    );
  }

  /// Accepts the raw form text so validation lives next to the server call.
  /// Decimals and negatives are rejected before any request is made.
  Future<void> save(String raw) async {
    final current = state;
    final currentFee = current is SettingsLoaded ? current.fee : 0;

    final trimmed = raw.trim();
    final fee = int.tryParse(trimmed);
    if (trimmed.isEmpty || fee == null || fee < 0) {
      emit(
        SettingsLoaded(
          currentFee,
          validationError: 'Enter a whole number of 0 or more.',
        ),
      );
      return;
    }

    emit(SettingsLoaded(currentFee, isSaving: true));
    final result = await setDeliveryFeeUseCase(fee);
    result.fold(
      (failure) => emit(
        SettingsLoaded(
          currentFee,
          feedbackMessage: failure.message,
          feedbackIsError: true,
        ),
      ),
      (_) => emit(
        SettingsLoaded(
          fee,
          feedbackMessage: 'Delivery fee updated.',
        ),
      ),
    );
  }
}

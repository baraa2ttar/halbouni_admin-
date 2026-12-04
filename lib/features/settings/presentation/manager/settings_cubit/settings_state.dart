part of 'settings_cubit.dart';

@immutable
sealed class SettingsState {
  const SettingsState();
}

final class SettingsInitial extends SettingsState {}

final class SettingsLoading extends SettingsState {}

final class SettingsLoaded extends SettingsState {
  final int fee;
  final bool isSaving;
  final String? feedbackMessage;
  final bool feedbackIsError;
  final String? validationError;

  const SettingsLoaded(
    this.fee, {
    this.isSaving = false,
    this.feedbackMessage,
    this.feedbackIsError = false,
    this.validationError,
  });
}

final class SettingsFailure extends SettingsState {
  final String message;
  const SettingsFailure(this.message);
}

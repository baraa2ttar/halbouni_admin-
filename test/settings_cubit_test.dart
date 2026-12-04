import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:halbouni_admin/core/errors/failure.dart';
import 'package:halbouni_admin/features/settings/domain/repos/settings_repo.dart';
import 'package:halbouni_admin/features/settings/domain/use_cases/fetch_delivery_fee_use_case.dart';
import 'package:halbouni_admin/features/settings/domain/use_cases/set_delivery_fee_use_case.dart';
import 'package:halbouni_admin/features/settings/presentation/manager/settings_cubit/settings_cubit.dart';

void main() {
  test('loads the current delivery fee', () async {
    final repo = _FakeSettingsRepo(fetchResult: right(1500));
    final cubit = _cubit(repo);
    addTearDown(cubit.close);

    await cubit.load();

    final state = cubit.state as SettingsLoaded;
    expect(state.fee, 1500);
    expect(state.feedbackMessage, isNull);
  });

  test('surfaces a friendly load failure', () async {
    final repo = _FakeSettingsRepo(
      fetchResult: left(const ServerFailure('Could not load settings.')),
    );
    final cubit = _cubit(repo);
    addTearDown(cubit.close);

    await cubit.load();

    final state = cubit.state as SettingsFailure;
    expect(state.message, 'Could not load settings.');
  });

  test('saves a whole number and reports success', () async {
    final repo = _FakeSettingsRepo(
      fetchResult: right(1500),
      setResult: right(null),
    );
    final cubit = _cubit(repo);
    addTearDown(cubit.close);
    await cubit.load();

    await cubit.save('2500');

    final state = cubit.state as SettingsLoaded;
    expect(state.fee, 2500);
    expect(state.feedbackMessage, 'Delivery fee updated.');
    expect(state.feedbackIsError, isFalse);
    expect(repo.lastSetFee, 2500);
  });

  test('rejects decimals before calling the server', () async {
    final repo = _FakeSettingsRepo(fetchResult: right(1500));
    final cubit = _cubit(repo);
    addTearDown(cubit.close);
    await cubit.load();

    await cubit.save('12.5');

    final state = cubit.state as SettingsLoaded;
    expect(state.fee, 1500);
    expect(state.validationError, isNotNull);
    expect(repo.setCalls, 0);
  });

  test('rejects negatives before calling the server', () async {
    final repo = _FakeSettingsRepo(fetchResult: right(1500));
    final cubit = _cubit(repo);
    addTearDown(cubit.close);
    await cubit.load();

    await cubit.save('-1');

    final state = cubit.state as SettingsLoaded;
    expect(state.fee, 1500);
    expect(state.validationError, isNotNull);
    expect(repo.setCalls, 0);
  });

  test('keeps the old fee when saving fails', () async {
    final repo = _FakeSettingsRepo(
      fetchResult: right(1500),
      setResult: left(const ServerFailure('Could not save the delivery fee.')),
    );
    final cubit = _cubit(repo);
    addTearDown(cubit.close);
    await cubit.load();

    await cubit.save('2500');

    final state = cubit.state as SettingsLoaded;
    expect(state.fee, 1500);
    expect(state.feedbackMessage, 'Could not save the delivery fee.');
    expect(state.feedbackIsError, isTrue);
  });
}

SettingsCubit _cubit(_FakeSettingsRepo repo) {
  return SettingsCubit(
    fetchDeliveryFeeUseCase: FetchDeliveryFeeUseCase(repo),
    setDeliveryFeeUseCase: SetDeliveryFeeUseCase(repo),
  );
}

class _FakeSettingsRepo implements SettingsRepo {
  final Either<Failure, int> fetchResult;
  final Either<Failure, void> setResult;

  int setCalls = 0;
  int? lastSetFee;

  _FakeSettingsRepo({
    required this.fetchResult,
    this.setResult = const Right(null),
  });

  @override
  Future<Either<Failure, int>> fetchDeliveryFee() async => fetchResult;

  @override
  Future<Either<Failure, void>> setDeliveryFee(int newFee) async {
    setCalls++;
    lastSetFee = newFee;
    return setResult;
  }
}

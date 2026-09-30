import 'package:equatable/equatable.dart';

class AsyncSection<T> extends Equatable {
  final bool isLoading;
  final T? data;
  final String? error;

  const AsyncSection({
    this.isLoading = false,
    this.data,
    this.error,
  });

  const AsyncSection.loading()
      : isLoading = true,
        data = null,
        error = null;

  const AsyncSection.success(T this.data)
      : isLoading = false,
        error = null;

  const AsyncSection.error(String this.error)
      : isLoading = false,
        data = null;

  bool get hasError => error != null;
  bool get hasData => data != null;

  @override
  List<Object?> get props => [isLoading, data, error];
}

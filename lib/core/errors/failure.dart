abstract class Failure {
  final String message;
  const Failure(this.message);

  @override
  String toString() => '$runtimeType: $message';
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

/// Client-side validation rejected the input before any request was made.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

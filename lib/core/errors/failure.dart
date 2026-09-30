abstract class Failure {
  final String message;
  Failure(this.message);

  @override
  String toString() => '$runtimeType: $message';
}

class ServerFailure extends Failure {
  ServerFailure(super.message);
}

/// Client-side validation rejected the input before any request was made.
class ValidationFailure extends Failure {
  ValidationFailure(super.message);
}

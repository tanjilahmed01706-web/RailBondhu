// Typed error spine for RailBondhu's data layer.
//
// Every recoverable I/O error is a [Failure] subclass carrying a stable,
// machine-readable [code] plus a human-readable [message]. Failures never
// leak localized strings to the UI and are always returned inside a [Result],
// never thrown.
//
// Implementations must be compared by [code] (value equality) so callers can
// switch exhaustively on the failure type without parsing strings.

/// Base sealed type for every data-layer failure.
sealed class Failure {
  const Failure({
    required this.code,
    required this.message,
    this.cause,
    this.stackTrace,
  });

  /// Stable machine-readable error code (e.g. `network_error`, `not_found`).
  final String code;

  /// Human-readable description of what went wrong.
  final String message;

  /// Underlying exception that caused this failure, if any.
  final Object? cause;

  /// Stack trace captured at the point of failure, if any.
  final StackTrace? stackTrace;

  @override
  String toString() => 'Failure($code: $message)';
}

/// A transient or permanent network error (no response could be received).
class NetworkFailure extends Failure {
  const NetworkFailure({
    super.code = 'network_error',
    super.message = 'Network error — please check your connection',
    super.cause,
    super.stackTrace,
  });
}

/// The requested resource does not exist.
class NotFoundFailure extends Failure {
  const NotFoundFailure({
    super.code = 'not_found',
    super.message = 'The requested resource was not found',
    super.cause,
    super.stackTrace,
  });
}

/// Authentication or authorization failed (missing/invalid session).
class AuthFailure extends Failure {
  const AuthFailure({
    super.code = 'auth_error',
    super.message = 'Authentication required — please sign in again',
    super.cause,
    super.stackTrace,
  });
}

/// The request was malformed or violated a business rule.
class ValidationFailure extends Failure {
  const ValidationFailure({
    super.code = 'validation_error',
    super.message = 'Validation error',
    super.cause,
    super.stackTrace,
  });
}

/// The server returned an unexpected or unrecoverable error.
class ServerFailure extends Failure {
  const ServerFailure({
    super.code = 'server_error',
    super.message = 'Server error — please try again later',
    super.cause,
    super.stackTrace,
  });
}

/// A sealed result of a fallible operation.
///
/// Always [Ok] on success or [Err] on failure. Never throws; callers switch
/// exhaustively on the two cases.
sealed class Result<T, F extends Failure> {
  const Result();

  /// Whether this result holds a successful [Ok] value.
  bool get isOk => this is Ok<T, F>;

  /// Whether this result holds an [Err] failure.
  bool get isErr => this is Err<T, F>;
}

/// A successful result carrying a value of type [T].
class Ok<T, F extends Failure> extends Result<T, F> {
  const Ok(this.value);

  /// The successfully produced value.
  final T value;

  @override
  String toString() => 'Ok($value)';
}

/// A failed result carrying a failure of type [F].
class Err<T, F extends Failure> extends Result<T, F> {
  const Err(this.error);

  /// The failure that occurred.
  final F error;

  @override
  String toString() => 'Err($error)';
}

/// Convenience extension for exhaustive pattern matching on [Result].
///
/// Usage:
///   result.when(
///     onOk: (value) => handle(value),
///     onErr: (failure) => showError(failure),
///   );
extension ResultWhen<T, F extends Failure> on Result<T, F> {
  void when({
    required void Function(T value) onOk,
    required void Function(F error) onErr,
  }) {
    if (this is Ok<T, F>) {
      // ignore: unnecessary_cast
      onOk((this as Ok<T, F>).value);
    } else {
      // ignore: unnecessary_cast
      onErr((this as Err<T, F>).error);
    }
  }
}

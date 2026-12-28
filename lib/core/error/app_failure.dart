/// Layer: Core (Error handling)
/// Purpose: Typed errors shared across features instead of throwing raw strings
/// or leaking SQLite/Dio exception types into the UI.
///
/// `sealed` lets Dart's `switch` expression check that every failure type is
/// handled exhaustively. Implementing [Exception] makes them valid `throw` targets.
sealed class AppFailure implements Exception {
  final String message;
  const AppFailure(this.message);

  @override
  String toString() => '$runtimeType: $message';
}

/// No connection, timeout, DNS failure, or unreachable host.
class NetworkFailure extends AppFailure {
  final int? statusCode;
  final String? endpoint;
  const NetworkFailure(super.message, {this.statusCode, this.endpoint});
}

/// The server was reached, but responded with an HTTP error (4xx / 5xx).
class ServerFailure extends AppFailure {
  final int? statusCode;
  final String? endpoint;
  const ServerFailure(super.message, {this.statusCode, this.endpoint});
}

/// JSON was missing fields, had the wrong types, or was malformed.
class ParsingFailure extends AppFailure {
  final String? source;
  const ParsingFailure(super.message, {this.source});
}

/// SQLite or local file read/write failed.
class StorageFailure extends AppFailure {
  const StorageFailure(super.message);
}

/// Sign-in, sign-up, or credential validation failed.
class AuthenticationFailure extends AppFailure {
  const AuthenticationFailure(super.message);
}

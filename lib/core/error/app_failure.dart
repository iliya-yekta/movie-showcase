sealed class AppFailure {
  final String message;
  const AppFailure(this.message);
}

class NetworkFailure extends AppFailure {
  final int? statusCode;
  final String? endpoint;
  const NetworkFailure(super.message, {this.statusCode, this.endpoint});
}

class ServerFailure extends AppFailure {
  final int? statusCode;
  final String? endpoint;
  const ServerFailure(super.message, {this.statusCode, this.endpoint});
}

class ParsingFailure extends AppFailure {
  final String? source;
  const ParsingFailure(super.message, {this.source});
}

class StorageFailure extends AppFailure {
  const StorageFailure(super.message);
}

class AuthenticationFailure extends AppFailure {
  const AuthenticationFailure(super.message);
}

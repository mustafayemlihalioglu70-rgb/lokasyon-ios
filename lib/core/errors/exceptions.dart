class AuthException implements Exception {
  final String message;
  final String code;
  const AuthException(this.message, this.code);

  @override
  String toString() => 'AuthException(code: $code, message: $message)';
}

class ServerException implements Exception {
  final String message;
  const ServerException(this.message);
}

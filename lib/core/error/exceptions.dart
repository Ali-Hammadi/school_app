class ServerException implements Exception {
  final String message;
  final int? statusCode;
  ServerException(this.message, {this.statusCode});
}

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
}

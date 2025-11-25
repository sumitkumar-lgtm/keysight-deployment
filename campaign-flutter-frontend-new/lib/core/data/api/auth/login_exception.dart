class AuthException implements Exception {}

class LoginException extends AuthException {
  LoginException(this.message);
  final String message;
}

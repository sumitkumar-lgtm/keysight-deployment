abstract class APIException implements Exception {
  APIException({
    required this.message,
    required this.code,
  });
  final String message;
  final int code;
}

class NetworkException extends APIException {
  NetworkException({
    required super.code,
    super.message = 'No Internet',
  });
}

class AuthException extends APIException {
  AuthException({required super.message, required super.code});
}

class ServerException extends APIException {
  ServerException({required super.message, required super.code});
}

class StorageException implements Exception {
  StorageException(this.message);
  final String message;
}

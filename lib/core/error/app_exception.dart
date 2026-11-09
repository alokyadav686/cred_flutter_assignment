class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException() : super('No internet connection. Please try again.');
}

class ServerException extends AppException {
  final int? statusCode;
  const ServerException([this.statusCode])
    : super('Server error. Please try again later.');
}

class ParsingException extends AppException {
  const ParsingException() : super('Unexpected response from server.');
}

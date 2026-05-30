/// A single, typed error surface for the data layer.
///
/// The repository catches low-level errors (socket, timeout, bad status,
/// malformed JSON) and rethrows them as one of these so the presentation layer
/// can show a friendly message without knowing about `http` internals.
sealed class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection.']);
}

class ServerException extends AppException {
  const ServerException([super.message = 'The server returned an error.']);
}

class ParsingException extends AppException {
  const ParsingException([super.message = 'Unexpected response format.']);
}

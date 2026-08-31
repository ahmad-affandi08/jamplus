class AppException implements Exception {
  const AppException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() {
    return 'AppException: $message';
  }
}

class DatabaseException extends AppException {
  const DatabaseException(super.message, {super.cause});
}

class ExportException extends AppException {
  const ExportException(super.message, {super.cause});
}

class EntryNotFoundException extends AppException {
  const EntryNotFoundException(super.message, {super.cause});
}

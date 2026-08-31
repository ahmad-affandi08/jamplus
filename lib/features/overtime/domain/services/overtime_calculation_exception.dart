class InvalidOvertimeRangeException implements Exception {
  const InvalidOvertimeRangeException(this.message);

  final String message;

  @override
  String toString() {
    return message;
  }
}

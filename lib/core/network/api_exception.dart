class ApiException implements Exception {
  final String userMessage;

  const ApiException(this.userMessage);

  @override
  String toString() => userMessage;
}

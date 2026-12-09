/// Exception representing a network or API failure with a user-friendly message.
class ApiException implements Exception {
  final String userMessage;

  const ApiException(this.userMessage);

  @override
  String toString() => userMessage;
}

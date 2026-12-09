class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.code,
    this.statusCode,
    this.details = const {},
  });

  final String message;
  final String? code;
  final int? statusCode;
  final Map<String, dynamic> details;

  bool get isAuthError => statusCode == 401 || statusCode == 403;

  @override
  String toString() {
    if (details.isEmpty) {
      return message;
    }
    final detailLines = details.entries
        .map((entry) => '${entry.key}: ${entry.value}')
        .join('\n');
    return '$message\n$detailLines';
  }
}

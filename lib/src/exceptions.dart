class CheckSlipException implements Exception {
  final String message;
  final dynamic data;

  CheckSlipException(this.message, {this.data});

  @override
  String toString() => 'CheckSlipException: $message';
}

class TodoFailure implements Exception {
  final String message;
  TodoFailure(this.message);

  @override
  String toString() => 'TodoFailure: $message';
}

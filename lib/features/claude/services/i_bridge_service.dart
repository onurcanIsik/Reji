/// Answers a request with a status code and a JSON body.
typedef BridgeHandler = Future<(int, Object?)> Function(
  String path,
  Map<String, dynamic> body,
);

abstract interface class IBridgeService {
  /// Returns false when the port is taken.
  Future<bool> start(BridgeHandler handler);

  Future<void> stop();
}

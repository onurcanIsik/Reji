import 'dart:convert';
import 'dart:io';

import 'package:reji_core/reji_core.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf;

import 'i_bridge_service.dart';

class BridgeService implements IBridgeService {
  BridgeService({this._port = Bridge.port});

  static const _maxBody = 1024 * 1024;

  final int _port;
  HttpServer? _server;

  int? get port => _server?.port;

  @override
  Future<bool> start(BridgeHandler handler) async {
    try {
      _server = await shelf.serve(
        (request) => _answer(request, handler),
        InternetAddress.loopbackIPv4,
        _port,
        poweredByHeader: null,
      );
      return true;
    } on SocketException {
      return false;
    }
  }

  @override
  Future<void> stop() async => _server?.close(force: true);

  Future<Response> _answer(Request request, BridgeHandler handler) async {
    if (request.method != 'POST' ||
        request.headers[Bridge.header] != Bridge.version ||
        request.headers.containsKey('origin') ||
        request.headers['host'] != '127.0.0.1:$port') {
      return _json(403, {'error': 'Not allowed.'});
    }
    if ((request.contentLength ?? _maxBody + 1) > _maxBody) {
      return _json(413, {'error': 'The request is too large.'});
    }
    try {
      final body = jsonDecode(await request.readAsString());
      if (body is! Map<String, dynamic>) throw const FormatException();
      final (status, result) = await handler('/${request.url.path}', body);
      return _json(status, result);
    } on FormatException {
      return _json(400, {'error': 'The request is not valid JSON.'});
    }
  }

  Response _json(int status, Object? body) => Response(
    status,
    body: jsonEncode(body),
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:reji_core/reji_core.dart';

class AppException implements Exception {
  const AppException(this.message);

  final String message;
}

/// Talks to the running Reji app.
class AppClient {
  AppClient({http.Client? client, int port = Bridge.port})
    : _client = client ?? http.Client(),
      _base = Uri(scheme: 'http', host: '127.0.0.1', port: port);

  /// The first build of an app can take many minutes.
  static const _timeout = Duration(minutes: 30);

  final http.Client _client;
  final Uri _base;

  Future<Object?> call(String tool, Map<String, dynamic> arguments) =>
      _post(Bridge.callPath, {'tool': tool, 'arguments': arguments});

  Future<Object?> _post(String path, Object body) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            _base.replace(path: path),
            headers: {
              'content-type': 'application/json',
              Bridge.header: Bridge.version,
            },
            body: jsonEncode(body),
          )
          .timeout(_timeout);
    } on Exception {
      throw const AppException(
        'Reji is not running. Ask the user to open the Reji app, then retry.',
      );
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const AppException('Unexpected answer from the Reji port.');
    }
    if (response.statusCode == 200) return decoded;
    throw AppException(
      decoded is Map && decoded['error'] is String
          ? decoded['error'] as String
          : 'Reji answered with status ${response.statusCode}.',
    );
  }
}

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reji_core/reji_core.dart';
import 'package:reji_mcp/reji_mcp.dart';
import 'package:test/test.dart';

void main() {
  test('sends the tool with the bridge header', () async {
    late http.Request sent;
    final app = AppClient(
      client: MockClient((request) async {
        sent = request;
        return http.Response.bytes(utf8.encode('{"app":"Çekim"}'), 200);
      }),
    );
    expect(await app.call('get_project', {'project_id': 1}), {'app': 'Çekim'});
    expect(sent.url.toString(), 'http://127.0.0.1:47810/call');
    expect(sent.headers[Bridge.header], Bridge.version);
    expect(jsonDecode(sent.body)['arguments'], {'project_id': 1});
  });

  test('passes on the reason of a failure', () {
    final app = AppClient(
      client: MockClient((_) async => http.Response('{"error":"No"}', 422)),
    );
    expect(
      app.call('x', {}),
      throwsA(isA<AppException>().having((e) => e.message, 'message', 'No')),
    );
  });

  test('explains that the app is closed', () {
    final app = AppClient(
      client: MockClient((_) => throw http.ClientException('refused')),
    );
    expect(
      app.call('x', {}),
      throwsA(
        isA<AppException>().having(
          (e) => e.message,
          'message',
          contains('not running'),
        ),
      ),
    );
  });
}

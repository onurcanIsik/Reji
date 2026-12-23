import 'dart:io';

import 'package:mcp_dart/mcp_dart.dart';
import 'package:reji_mcp/reji_mcp.dart';

Future<void> main() async {
  final server = createServer(AppClient());
  server.server.onclose = () => exit(0);
  await server.connect(StdioServerTransport());
}

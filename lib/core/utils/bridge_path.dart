import 'dart:io';

import 'package:path/path.dart' as p;

/// The `reji-mcp` that comes inside the app. Null in a build without it.
String? bundledBridge() {
  final app = p.dirname(p.dirname(Platform.resolvedExecutable));
  final path = p.join(app, 'Helpers', 'reji-mcp');
  return File(path).existsSync() ? path : null;
}

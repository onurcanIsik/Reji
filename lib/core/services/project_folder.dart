import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Everything that Reji makes for a project is in this folder.
Future<Directory> projectFolder(int projectId) async => Directory(
  p.join(
    (await getApplicationSupportDirectory()).path,
    'projects',
    '$projectId',
  ),
);

/// A folder for one kind of files, created when it is missing.
Future<String> projectSubfolder(int projectId, String name) async {
  final folder = Directory(p.join((await projectFolder(projectId)).path, name));
  await folder.create(recursive: true);
  return folder.path;
}

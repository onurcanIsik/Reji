import 'package:flutter_riverpod/misc.dart';
import 'package:reji/core/models/project.dart';
import 'package:reji/core/models/timeline.dart';
import 'package:reji/core/models/video_brief.dart';
import 'package:reji/core/services/storage_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

StorageService memoryStorage() => StorageService(
  factory: databaseFactoryFfiNoIsolate,
  path: inMemoryDatabasePath,
);

/// Closes the database with the widget tree. Open in-memory databases share
/// their data, so one left open would leak into the next test.
Override storageOverride(StorageService storage) =>
    storageServiceProvider.overrideWith((ref) {
      ref.onDispose(storage.close);
      return storage;
    });

/// Four apps and six projects.
Future<StorageService> sampleStorage() async {
  final storage = memoryStorage();
  final db = await storage.database;
  final apps = <String, int>{};
  for (final name in ['Damla', 'Ritim', 'Rota', 'Kare']) {
    apps[name] = await db.insert('apps', {
      'path': '/Users/me/Projects/${name.toLowerCase()}',
      'name': name,
      'platforms': '["iOS","Android"]',
      'font': 'Inter SemiBold',
      'slogan_tr': '',
      'slogan_en': '',
    });
  }
  for (final (title, app, status, seconds, frames) in const [
    ('Damla lansman', 'Damla', ProjectStatus.draft, 15, null),
    ('Karakterlerle tanış', 'Damla', ProjectStatus.recording, 0, null),
    ('Mağaza görselleri', 'Damla', ProjectStatus.ready, 0, 5),
    ('10 saniyede beat', 'Ritim', ProjectStatus.ready, 10, null),
    ('Haritamız doluyor', 'Rota', ProjectStatus.draft, 18, null),
    ('Bugünün bulmacası', 'Kare', ProjectStatus.ready, 8, null),
  ]) {
    await db.insert('projects', {
      'app_id': apps[app],
      'title': title,
      'output': VideoOutput.reel.name,
      'language': VideoLanguage.both.name,
      'narration': Narration.voice.name,
      'note': '',
      'status': status.name,
      'duration_ms': seconds * 1000,
      'frame_count': frames,
      'created_at': 0,
    });
  }
  return storage;
}

/// The first project of [sampleStorage].
const sampleProject = Project(
  id: 1,
  title: 'Damla lansman',
  app: 'Damla',
  language: VideoLanguage.both,
  status: ProjectStatus.draft,
);

/// Gives the first project two recordings and four clips.
Future<void> addSampleEdit(StorageService storage) async {
  final db = await storage.database;
  for (final (name, seconds) in const [('giris', 8), ('sohbet', 21)]) {
    await db.insert('media', {
      'project_id': 1,
      'name': '$name.mp4',
      'kind': MediaKind.recording.name,
      'path': '/clips/$name.mp4',
      'length_ms': seconds * 1000,
    });
  }
  for (final (id, track, label, start, end, language) in const [
    ('v1', 'video', 'giris.mp4', 0.0, 5.0, null),
    ('v2', 'video', 'sohbet.mp4', 5.0, 15.0, null),
    ('t1', 'text', 'Hook', 0.6, 4.6, 'tr'),
    ('t2', 'text', 'Hook in English', 0.6, 4.6, 'en'),
  ]) {
    await db.insert('clips', {
      'project_id': 1,
      'id': id,
      'track': track,
      'label': label,
      'start_at': start,
      'end_at': end,
      'media_start': 0.0,
      'language': language,
    });
  }
}

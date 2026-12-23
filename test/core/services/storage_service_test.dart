import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:reji/core/failure.dart';
import 'package:reji/core/models/project.dart';
import 'package:reji/core/models/video_brief.dart';
import 'package:reji/core/services/storage_service.dart';
import 'package:reji/features/apps/repo/apps_repo.dart';
import 'package:reji/features/home/repo/home_repo.dart';
import 'package:reji/features/production/services/i_voice_service.dart';
import 'package:reji/features/settings/repo/settings_repo.dart';
import 'package:reji/features/settings/repo/settings_state.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const _project = AppProject(
  path: '/Users/me/Projects/my_app',
  name: 'My App',
  platforms: ['iOS', 'macOS'],
);

const _brief = VideoBrief(
  app: _project,
  output: VideoOutput.reel,
  language: VideoLanguage.tr,
  narration: Narration.textOnly,
  note: 'Kısa olsun',
);

void main() {
  late Directory folder;
  late StorageService storage;

  StorageService open() => StorageService(
    factory: databaseFactoryFfi,
    path: '${folder.path}/reji.db',
  );

  Future<void> restart() async {
    await storage.close();
    storage = open();
  }

  setUp(() {
    folder = Directory.systemTemp.createTempSync('reji_db');
    storage = open();
  });

  tearDown(() async {
    await storage.close();
    folder.deleteSync(recursive: true);
  });

  test('keeps apps after a restart', () async {
    final app = (await AppsRepo(storage).add(_project))
        .getOrElse(() => fail(''));
    await AppsRepo(storage).update(app.copyWith(sloganTr: 'Yeni slogan'));
    await restart();

    final apps = (await AppsRepo(storage).getApps()).getOrElse(() => fail(''));
    expect(apps, [app.copyWith(sloganTr: 'Yeni slogan')]);
  });

  test('adds the same folder once', () async {
    final first = await AppsRepo(storage).add(_project);
    expect(await AppsRepo(storage).add(_project), first);
  });

  test('keeps projects and their status after a restart', () async {
    final app = (await AppsRepo(storage).add(_project))
        .getOrElse(() => fail(''));
    final first = (await HomeRepo(
      storage,
    ).create(app.id, _brief)).getOrElse(() => fail(''));
    await HomeRepo(storage).create(app.id, _brief);
    await HomeRepo(storage).setStatus(first.id, ProjectStatus.draft);
    await restart();

    final projects = (await HomeRepo(
      storage,
    ).getProjects()).getOrElse(() => fail(''));
    expect(projects.map((p) => p.title), [
      'My App tanıtımı 2',
      'My App tanıtımı',
    ]);
    expect(projects.last.status, ProjectStatus.draft);
    expect(projects.last.output, VideoOutput.reel);
    expect(projects.last.language, VideoLanguage.tr);
    final rows = await (await storage.database).query('projects');
    expect(rows.first['note'], 'Kısa olsun');
  });

  test('keeps settings after a restart, even with no permissions', () async {
    final changed = SettingsRepo.defaults.copyWith(
      outputFolder: '/Users/me/Videolar',
      permissions: {},
      voice: VoiceOption.off,
      character: VoiceCharacter.kaan,
    );
    await SettingsRepo(storage).save(changed);
    await restart();

    final settings = await SettingsRepo(storage).getSettings();
    expect(settings.getOrElse(() => fail('')), changed);
  });

  test('upgrades a database from the first version', () async {
    final old = await databaseFactoryFfi.openDatabase(
      '${folder.path}/reji.db',
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE projects (id INTEGER PRIMARY KEY, status TEXT)',
          );
          await db.insert('projects', {'status': 'draft'});
        },
      ),
    );
    await old.close();

    final db = await storage.database;
    expect(await db.query('projects'), [
      {'id': 1, 'status': 'recording', 'paused': 0, 'session_id': null},
    ]);
    expect(await db.query('steps'), isEmpty);
    expect(await db.query('activity'), isEmpty);
    expect(await db.query('clips'), isEmpty);
  });

  test('uses the default settings on the first start', () async {
    final settings = await SettingsRepo(storage).getSettings();
    expect(settings.getOrElse(() => fail('')), SettingsRepo.defaults);
  });

  test('reports a failure when the file is not a database', () async {
    File('${folder.path}/reji.db').writeAsStringSync('bozuk dosya ' * 100);
    final result = await HomeRepo(storage).getProjects();
    expect(result.fold((f) => f, (_) => null), isA<StorageFailure>());
    File('${folder.path}/reji.db').deleteSync();
  });
}

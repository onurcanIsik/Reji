import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reji/core/services/i_program_service.dart';
import 'package:reji/core/services/storage_service.dart';
import 'package:reji/core/theme/reji_theme.dart';
import 'package:reji/features/edit/view/edit_view.dart';
import 'package:reji/features/export/repo/export_repo.dart';

import '../../helpers/fake_claude.dart';
import '../../helpers/fake_recorder.dart';
import '../../helpers/fake_studio.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_storage.dart';

void main() {
  late StorageService storage;
  late FakeRender render;
  late Directory folder;

  setUp(() => folder = Directory.systemTemp.createTempSync('reji_export'));
  tearDown(() => folder.deleteSync(recursive: true));

  Future<void> open(WidgetTester tester, {bool isEmpty = false}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = RejiSize.minWindow;
    addTearDown(tester.view.reset);
    storage = await sampleStorage();
    render = FakeRender();
    if (!isEmpty) await addSampleEdit(storage);
    final db = await storage.database;
    await db.insert('settings', {'key': 'output_folder', 'value': folder.path});
    tester.useSystemLanguage('tr');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...FakeSound().asOverrides,
          storageOverride(storage),
          FakeClaude().asOverride,
          FakeRecorder().asOverride,
          render.asOverride,
        ],
        child: testApp(const EditView(project: sampleProject)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dışa aktar'));
    await tester.pumpAndSettle();
  }

  final start = find.widgetWithText(FilledButton, 'Dışa aktar').last;

  Future<void> export(WidgetTester tester) async {
    await tester.tap(start);
    // Files are really written between the frames.
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pumpAndSettle();
  }

  testWidgets('exports a video for each language', (tester) async {
    await open(tester);
    expect(find.textContaining('damla-lansman-en.mp4'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Yaz kampanyası');
    await tester.tap(find.text('1080 × 1920'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('720 × 1280').last);
    await tester.pumpAndSettle();

    await export(tester);
    expect(find.text('Hazır'), findsNWidgets(2));
    expect(find.text("Finder'da göster"), findsOneWidget);
    expect(render.jobs.map((job) => job.output.split('/').last), [
      'yaz-kampanyasi-tr.mp4',
      'yaz-kampanyasi-en.mp4',
    ]);
    expect(render.jobs.first.width, 720);
    expect(render.jobs.first.clips.map((clip) => clip.label), contains('Hook'));
    expect(
      render.jobs.last.clips.map((clip) => clip.label),
      isNot(contains('Hook')),
    );
    final db = await storage.database;
    expect((await db.query('projects')).first['status'], 'ready');
  });

  testWidgets('shows why it failed', (tester) async {
    await open(tester);
    render.error = const ProgramException('Disk dolu');
    await export(tester);
    expect(find.textContaining('Disk dolu'), findsOneWidget);
    expect(start, findsOneWidget);
  });

  testWidgets('has nothing to export without clips', (tester) async {
    await open(tester, isEmpty: true);
    expect(tester.widget<FilledButton>(start).enabled, isFalse);
    expect(find.textContaining('bir şey yok'), findsOneWidget);
  });

  test('never replaces a file', () {
    File('${folder.path}/video-tr.mp4').createSync();
    expect(
      ExportRepo.freePath(folder.path, 'video-tr', '.mp4'),
      '${folder.path}/video-tr-2.mp4',
    );
  });
}

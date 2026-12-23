import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reji/core/app/reji_app.dart';
import 'package:reji/core/theme/reji_theme.dart';
import 'package:reji/features/home/widgets/project_card.dart';
import 'package:reji/features/new_video/repo/new_video_provider.dart';
import 'package:reji/features/new_video/repo/new_video_repo.dart';

import '../../helpers/fake_recorder.dart';
import '../../helpers/fake_studio.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_storage.dart';

class _FixedFolderRepo extends NewVideoRepo {
  const _FixedFolderRepo(this.path);

  final String path;

  @override
  Future<String?> pickFolder() async => path;
}

void main() {
  late Directory folder;

  setUp(() => folder = Directory.systemTemp.createTempSync('reji_test'));
  tearDown(() => folder.deleteSync(recursive: true));

  Future<void> openApps(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = RejiSize.minWindow;
    addTearDown(tester.view.reset);
    final storage = await sampleStorage();
    tester.useSystemLanguage('tr');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...FakeSound().asOverrides,
          storageOverride(storage),
          FakeRecorder().asOverride,
          newVideoRepoProvider.overrideWithValue(_FixedFolderRepo(folder.path)),
        ],
        child: const RejiApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text("App'lerim"));
    await tester.pumpAndSettle();
  }

  testWidgets('keeps an edited slogan per app', (tester) async {
    await openApps(tester);
    expect(find.text('3 proje'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Yeni slogan');
    await tester.tap(find.text('Ritim'));
    await tester.pumpAndSettle();
    expect(find.text('Yeni slogan'), findsNothing);

    await tester.tap(find.text('Damla'));
    await tester.pumpAndSettle();
    expect(find.text('Yeni slogan'), findsOneWidget);
  });

  testWidgets('deletes an app with its projects', (tester) async {
    await openApps(tester);
    await tester.tap(find.text('Damla').first, buttons: kSecondaryMouseButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sil'));
    await tester.pumpAndSettle();
    expect(find.textContaining('App ve 3 projesi'), findsOneWidget);
    await tester.tap(find.text('Sil'));
    await tester.pumpAndSettle();
    expect(find.text('Damla'), findsNothing);
    expect(find.text('Ritim için video yap'), findsOneWidget);

    await tester.tap(find.text('Projeler'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectCard), findsNWidgets(3));
  });

  testWidgets('starts a video with the project filled in', (tester) async {
    await openApps(tester);
    await tester.tap(find.text('Damla için video yap'));
    await tester.pumpAndSettle();
    expect(find.text('Tanındı'), findsOneWidget);
    expect(find.text('~/Projects/damla'), findsWidgets);
  });

  testWidgets('adds an app from a folder', (tester) async {
    File('${folder.path}/pubspec.yaml').writeAsStringSync(
      'name: my_app\ndependencies:\n  flutter:\n    sdk: flutter\n',
    );
    await openApps(tester);
    await tester.tap(find.text('App ekle'));
    await tester.pumpAndSettle();
    expect(find.text('My App için video yap'), findsOneWidget);
    expect(find.text('0 proje'), findsOneWidget);
  });

  testWidgets('explains why a folder cannot be added', (tester) async {
    await openApps(tester);
    await tester.tap(find.text('App ekle'));
    await tester.pumpAndSettle();
    expect(
      find.text('Bu klasörde Flutter projesi bulunamadı.'),
      findsOneWidget,
    );
  });
}

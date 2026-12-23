import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reji/core/app/reji_app.dart';
import 'package:reji/core/l10n/l10n.dart';
import 'package:reji/core/l10n/labels.dart';
import 'package:reji/core/theme/reji_theme.dart';
import 'package:reji/features/edit/view/edit_view.dart';
import 'package:reji/features/new_video/repo/new_video_provider.dart';
import 'package:reji/features/new_video/repo/new_video_repo.dart';
import 'package:reji/features/production/view/production_view.dart';

import '../../helpers/fake_claude.dart';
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

  void createFlutterProject() {
    File('${folder.path}/pubspec.yaml').writeAsStringSync(
      'name: my_app\ndependencies:\n  flutter:\n    sdk: flutter\n',
    );
    Directory('${folder.path}/ios').createSync();
    Directory('${folder.path}/android').createSync();
  }

  Future<void> openDialog(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = RejiSize.minWindow;
    addTearDown(tester.view.reset);
    tester.useSystemLanguage('tr');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...FakeSound().asOverrides,
          storageOverride(memoryStorage()),
          FakeClaude().asOverride,
          FakeRecorder().asOverride,
          newVideoRepoProvider.overrideWithValue(_FixedFolderRepo(folder.path)),
        ],
        child: const RejiApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yeni video'));
    await tester.pumpAndSettle();
  }

  bool canStart(WidgetTester tester) => tester
      .widget<FilledButton>(find.widgetWithText(FilledButton, 'Başlat'))
      .enabled;

  test('recognizes a Flutter project', () async {
    createFlutterProject();
    final result = await const NewVideoRepo().inspect(folder.path);
    final app = result.getOrElse(() => fail('not recognized'));
    expect(app.name, 'My App');
    expect(app.summary(L10n.current), 'Flutter projesi, iOS ve Android');
  });

  test('rejects a plain Dart package', () async {
    File('${folder.path}/pubspec.yaml').writeAsStringSync('name: tool\n');
    final result = await const NewVideoRepo().inspect(folder.path);
    expect(result.isLeft(), isTrue);
  });

  testWidgets('goes from the folder to production and the editor', (
    tester,
  ) async {
    createFlutterProject();
    await openDialog(tester);
    expect(canStart(tester), isFalse);

    await tester.tap(find.text('Klasör seç'));
    await tester.pumpAndSettle();
    expect(find.text('Tanındı'), findsOneWidget);

    await tester.tap(find.text('TR'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Başlat'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductionView), findsOneWidget);
    expect(find.textContaining('My App, Reel, TR'), findsOneWidget);

    await tester.tap(find.text('Editörde aç'));
    await tester.pumpAndSettle();
    expect(find.byType(EditView), findsOneWidget);

    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    expect(find.text('My App tanıtımı'), findsOneWidget);
    expect(find.text('Çekimde'), findsOneWidget);
    await tester.tap(find.text("App'lerim"));
    await tester.pumpAndSettle();
    expect(find.text('1 proje'), findsOneWidget);
  });

  testWidgets('explains why a folder is not accepted', (tester) async {
    await openDialog(tester);
    await tester.tap(find.text('Klasör seç'));
    await tester.pumpAndSettle();
    expect(
      find.text('Bu klasörde Flutter projesi bulunamadı.'),
      findsOneWidget,
    );
    expect(canStart(tester), isFalse);
  });
}

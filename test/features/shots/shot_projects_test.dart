import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reji/core/app/app_sidebar.dart';
import 'package:reji/core/app/reji_app.dart';
import 'package:reji/core/models/video_brief.dart';
import 'package:reji/core/services/storage_service.dart';
import 'package:reji/core/theme/reji_theme.dart';
import 'package:reji/features/home/repo/home_repo.dart';
import 'package:reji/features/home/widgets/project_card.dart';
import 'package:reji/features/shots/view/shots_view.dart';
import 'package:reji/features/shots/widgets/shot_project_card.dart';

import '../../helpers/fake_recorder.dart';
import '../../helpers/fake_studio.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_storage.dart';

const _app = AppProject(
  path: '/Users/me/Projects/damla',
  name: 'Damla',
  platforms: ['iOS'],
);

VideoBrief _brief(VideoOutput output) => VideoBrief(
  app: _app,
  output: output,
  language: VideoLanguage.tr,
  narration: Narration.textOnly,
  note: '',
);

Future<void> _pump(WidgetTester tester, StorageService storage) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = RejiSize.minWindow;
  addTearDown(tester.view.reset);
  tester.useSystemLanguage('tr');
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...FakeSound().asOverrides,
        storageOverride(storage),
        FakeRecorder().asOverride,
      ],
      child: const RejiApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openSection(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(AppSidebar),
      matching: find.text('Mağaza görselleri'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the section opens the screenshots of a video', (tester) async {
    await _pump(tester, await sampleStorage());
    await _openSection(tester);
    expect(find.byType(ShotProjectCard), findsWidgets);
    await tester.tap(find.byType(ShotProjectCard).first);
    await tester.pumpAndSettle();
    expect(find.byType(ShotsView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a project without a video is only in the section', (
    tester,
  ) async {
    final storage = await sampleStorage();
    await HomeRepo(storage).create(1, _brief(VideoOutput.storeShots));
    await _pump(tester, storage);
    expect(find.byType(ProjectCard), findsNWidgets(6));
    expect(find.text('Damla görselleri'), findsNothing);
    await _openSection(tester);
    expect(find.text('Damla görselleri'), findsOneWidget);
  });

  testWidgets('asks only what screenshots need', (tester) async {
    await _pump(tester, memoryStorage());
    await _openSection(tester);
    expect(find.textContaining('Henüz görsel yok.'), findsOneWidget);
    await tester.tap(find.text('Yeni görseller'));
    await tester.pumpAndSettle();
    expect(find.text('Dil'), findsOneWidget);
    expect(find.text('Ne yapsın?'), findsNothing);
    expect(find.text('Reel'), findsNothing);
  });

  test('videos and screenshots are numbered apart', () async {
    final storage = memoryStorage();
    addTearDown(storage.close);
    await (await storage.database).insert('apps', {
      'path': _app.path,
      'name': _app.name,
      'platforms': '["iOS"]',
      'font': 'Inter',
      'slogan_tr': '',
      'slogan_en': '',
    });
    final titles = [
      for (final output in const [
        VideoOutput.reel,
        VideoOutput.storeShots,
        VideoOutput.both,
        VideoOutput.storeShots,
      ])
        (await HomeRepo(storage).create(
          1,
          _brief(output),
        )).fold((failure) => failure.message, (project) => project.title),
    ];
    expect(titles, [
      'Damla tanıtımı',
      'Damla görselleri',
      'Damla tanıtımı 2',
      'Damla görselleri 2',
    ]);
  });
}

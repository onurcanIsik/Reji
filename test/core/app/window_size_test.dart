import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reji/core/app/reji_app.dart';
import 'package:reji/core/failure.dart';
import 'package:reji/core/models/project.dart';
import 'package:reji/core/models/video_brief.dart';
import 'package:reji/core/theme/reji_theme.dart';
import 'package:reji/features/home/repo/home_provider.dart';
import 'package:reji/features/home/repo/home_repo.dart';

import '../../helpers/fake_studio.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_storage.dart';

class _ManyAppsRepo extends HomeRepo {
  _ManyAppsRepo() : super(memoryStorage());

  @override
  Future<Either<Failure, List<Project>>> getProjects() async => Right([
    for (var i = 0; i < 20; i++)
      Project(
        id: i,
        title: 'Çok uzun bir proje başlığı, karta sığmayacak kadar $i',
        app: 'Uygulama $i',
        output: VideoOutput.storeShots,
        language: VideoLanguage.both,
        status: ProjectStatus.recording,
      ),
  ]);
}

Future<void> _pump(WidgetTester tester, Size size, {HomeRepo? repo}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  final storage = repo == null ? await sampleStorage() : memoryStorage();
  tester.useSystemLanguage('tr');
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...FakeSound().asOverrides,
        storageOverride(storage),
        if (repo != null) homeRepoProvider.overrideWithValue(repo),
      ],
      child: const RejiApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final size in const [
    Size(500, 400),
    Size(800, 600),
    Size(1180, 400),
    RejiSize.minContent,
    Size(2560, 1400),
  ]) {
    testWidgets('no screen overflows at ${size.width}x${size.height}', (
      tester,
    ) async {
      await _pump(tester, size);
      Future<void> tap(Finder finder) async {
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      await tap(find.text("App'lerim"));
      await tap(find.text('Ritim'));
      await tap(find.text('Ayarlar'));
      await tap(find.text('Projeler'));
      await tap(find.text('Yeni video'));
      await tap(find.text('Vazgeç'));
      await tap(find.text('Karakterlerle tanış'));
      await tap(find.text('Editörde aç'));
      await tap(find.text('Dışa aktar'));
      expect(find.text('Editöre dön'), findsOneWidget);
    });
  }

  testWidgets('scrolls the filter when there are many apps', (tester) async {
    await _pump(tester, RejiSize.minContent, repo: _ManyAppsRepo());
    expect(find.text('Yeni video').hitTestable(), findsOneWidget);
  });
}

import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reji/core/app/reji_app.dart';
import 'package:reji/core/failure.dart';
import 'package:reji/core/models/project.dart';
import 'package:reji/core/models/timeline.dart';
import 'package:reji/core/services/storage_service.dart';
import 'package:reji/core/theme/reji_theme.dart';
import 'package:reji/features/home/repo/home_provider.dart';
import 'package:reji/features/home/repo/home_repo.dart';
import 'package:reji/features/home/widgets/project_card.dart';

import '../../helpers/fake_recorder.dart';
import '../../helpers/fake_studio.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_storage.dart';

class _FailingRepo extends HomeRepo {
  _FailingRepo() : super(memoryStorage());

  @override
  Future<Either<Failure, List<Project>>> getProjects() async =>
      const Left(StorageFailure('Disk okunamadı'));
}

Future<void> _pump(
  WidgetTester tester, {
  HomeRepo? repo,
  StorageService? storage,
}) async {
  final opened = storage ?? await sampleStorage();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = RejiSize.minWindow;
  addTearDown(tester.view.reset);
  tester.useSystemLanguage('tr');
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...FakeSound().asOverrides,
        storageOverride(opened),
        FakeRecorder().asOverride,
        if (repo != null) homeRepoProvider.overrideWithValue(repo),
      ],
      child: const RejiApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('lists all projects at the minimum window size', (tester) async {
    await _pump(tester);
    expect(find.byType(ProjectCard), findsNWidgets(6));
    expect(find.text('0:15'), findsOneWidget);
    expect(find.text('5 kare'), findsOneWidget);
  });

  test('shows the first recording as the cover', () async {
    final storage = await sampleStorage();
    addTearDown(storage.close);
    final db = await storage.database;
    for (final (name, kind) in const [
      ('ses.wav', MediaKind.speech),
      ('ana.mp4', MediaKind.recording),
      ('son.mp4', MediaKind.recording),
    ]) {
      await db.insert('media', {
        'project_id': 1,
        'name': name,
        'path': '/tmp/$name',
        'kind': kind.name,
        'length_ms': 1000,
      });
    }
    final projects = (await HomeRepo(
      storage,
    ).getProjects()).getOrElse(() => const []);
    expect(projects.last.cover?.name, 'ana.mp4');
    expect(projects.first.cover, isNull);
  });

  testWidgets('starts empty', (tester) async {
    await _pump(tester, storage: memoryStorage());
    expect(find.text('Henüz video yok. Yeni video ile başla.'), findsOneWidget);
    await tester.tap(find.text("App'lerim"));
    await tester.pumpAndSettle();
    expect(find.textContaining('Henüz app yok.'), findsOneWidget);
  });

  testWidgets('deletes a project after a confirmation', (tester) async {
    await _pump(tester);
    Future<void> openConfirmation() async {
      await tester.tap(
        find.text('10 saniyede beat'),
        buttons: kSecondaryMouseButton,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sil'));
      await tester.pumpAndSettle();
    }

    await openConfirmation();
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectCard), findsNWidgets(6));

    await openConfirmation();
    await tester.tap(find.text('Sil'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectCard), findsNWidgets(5));
    expect(find.text('10 saniyede beat'), findsNothing);
  });

  testWidgets('filters by app', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('Ritim'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectCard), findsOneWidget);
    expect(find.text('10 saniyede beat'), findsOneWidget);
  });

  testWidgets('searches with Turkish letters', (tester) async {
    await _pump(tester);
    await tester.enterText(find.byType(TextField), 'TANIŞ');
    await tester.pumpAndSettle();
    expect(find.byType(ProjectCard), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'yok böyle');
    await tester.pumpAndSettle();
    expect(find.text('Eşleşen proje yok.'), findsOneWidget);
  });

  testWidgets('shows the failure message', (tester) async {
    await _pump(tester, repo: _FailingRepo(), storage: memoryStorage());
    expect(find.text('Disk okunamadı'), findsOneWidget);
  });

  testWidgets('keeps the search when switching sections', (tester) async {
    await _pump(tester);
    await tester.enterText(find.byType(TextField), 'harita');
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
    expect(find.byType(ProjectCard), findsNothing);
    expect(find.text('Claude bağlantısı'), findsOneWidget);

    await tester.tap(find.text('Projeler'));
    await tester.pumpAndSettle();
    expect(find.text('harita'), findsOneWidget);
    expect(find.byType(ProjectCard), findsOneWidget);
  });
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:reji/core/models/shot.dart';
import 'package:reji/core/models/shot_layouts.dart';
import 'package:reji/core/models/timeline.dart';
import 'package:reji/core/models/video_brief.dart';
import 'package:reji/core/services/storage_service.dart';
import 'package:reji/core/theme/reji_theme.dart';
import 'package:reji/features/settings/repo/settings_provider.dart';
import 'package:reji/features/settings/repo/settings_repo.dart';
import 'package:reji/features/shots/repo/shots_provider.dart';
import 'package:reji/features/shots/repo/shots_state.dart';
import 'package:reji/features/shots/view/shots_view.dart';
import 'package:reji/features/shots/widgets/shot_canvas.dart';

import '../../helpers/fake_claude.dart';
import '../../helpers/fake_recorder.dart';
import '../../helpers/fake_studio.dart';
import '../../helpers/test_storage.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.path);

  final String path;

  @override
  Future<String?> getApplicationSupportPath() async => path;
}

void main() {
  late StorageService storage;
  late Directory folder;
  late FakeRender render;
  late ProviderContainer container;

  setUp(() async {
    storage = await sampleStorage();
    await addSampleEdit(storage);
    folder = await Directory.systemTemp.createTemp('reji_shots');
    PathProviderPlatform.instance = _Paths(folder.path);
    render = FakeRender();
    container = ProviderContainer(
      overrides: [
        storageOverride(storage),
        FakeClaude().asOverride,
        FakeRecorder().asOverride,
        render.asOverride,
        ...FakeSound().asOverrides,
      ],
    );
  });
  tearDown(() async {
    container.dispose();
    await folder.delete(recursive: true);
  });

  final provider = shotsProvider(1);
  ShotsNotifier notifier() => container.read(provider.notifier);
  ShotsState state() => container.read(provider);

  Future<void> load() async {
    container.listen(provider, (_, _) {});
    await notifier().load();
  }

  Future<void> saved() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await pumpEventQueue();
  }

  group('images', () {
    test('are added, copied, ordered and kept', () async {
      await load();
      expect(state().sizes, ShotSize.values);
      notifier()
        ..add()
        ..duplicate();
      final [first, second] = state().shots;
      expect(state().shot!.id, second.id);
      notifier().move(-1);
      expect(state().shots.map((s) => s.id), [second.id, first.id]);

      notifier()
        ..select(first.id)
        ..copyToOtherLanguage();
      expect(state().language, VideoLanguage.en);
      expect(state().shots, hasLength(1));
      await saved();
      final before = state().all;
      await notifier().load();
      expect(state().all, before);

      notifier().delete();
      expect(state().shots, isEmpty);
      await saved();
      expect(await (await storage.database).query('shots'), hasLength(2));
    });

    test('undo brings back everything before a change', () async {
      await load();
      notifier().add();
      final title = state().shot!.layers.last;
      notifier()
        ..selectLayer(title.id)
        ..remember()
        ..changeLayer(title.copyWith(text: 'Bir'))
        ..changeLayer(title.copyWith(text: 'Bir iki'));
      expect(state().layer!.text, 'Bir iki');
      notifier().undo();
      expect(state().layer!.text, title.text);
      notifier().undo();
      expect(state().shots, isEmpty);
    });

    test('a new layout keeps texts, screens and pictures', () async {
      await load();
      notifier().add();
      final shot = state().shot!;
      notifier()
        ..selectLayer(shot.layers.last.id)
        ..changeLayer(shot.layers.last.copyWith(text: 'Tek dokunuş'));
      notifier().addText();
      notifier().applyLayout(ShotLayout.duo);
      final layers = state().shot!.layers;
      final phones = layers.where((l) => l.kind == LayerKind.phone);
      expect(phones, hasLength(2));
      expect(phones.map((l) => l.media), everyElement('giris.mp4'));
      expect(
        layers.where((l) => l.kind == LayerKind.text).map((l) => l.text),
        containsAll(['Tek dokunuş', 'Yazını buraya yaz']),
      );
    });

    test('one look can be used for all', () async {
      await load();
      notifier()
        ..add()
        ..add()
        ..applyPalette(shotPalettes[4])
        ..applyLookToAll();
      expect({for (final shot in state().shots) shot.background}, hasLength(1));
      expect(state().shots.first.layers.last.color, shotPalettes[4].text);
    });
  });

  testWidgets('exports one image, or all for every store', (tester) async {
    await tester.runAsync(() async {
      final out = '${folder.path}/out';
      await SettingsRepo(storage)
          .save(SettingsRepo.defaults.copyWith(outputFolder: out));
      container.read(settingsProvider);
      await pumpEventQueue();
      await load();
      notifier()
        ..add()
        ..add();
      expect(await notifier().export(isAll: true), isNotNull);
      final names = [
        for (final path in render.saved) path.replaceFirst('$out/', ''),
      ];
      expect(names, [
        'damla-lansman-magaza/app-store/tr-01.png',
        'damla-lansman-magaza/app-store/tr-02.png',
        'damla-lansman-magaza/google-play/tr-01.png',
        'damla-lansman-magaza/google-play/tr-02.png',
      ]);
      expect(render.sizes.toSet(), {(1290, 2796), (1080, 1920)});

      render.saved.clear();
      await notifier().export(isAll: false);
      expect(render.saved, hasLength(2));
      expect(render.saved.first, endsWith('tr-02-2.png'));
    });
  });

  testWidgets('layers can be dragged, edited and deleted', (tester) async {
    tester.view
      ..physicalSize = const Size(1400, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildRejiTheme(),
          home: const ShotsView(project: sampleProject),
        ),
      ),
    );
    // Files are really read between the frames.
    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 40));
      }
      await tester.pumpAndSettle();
    }

    await settle();
    expect(find.textContaining('Henüz görsel yok'), findsOneWidget);
    await tester.tap(find.text('Görsel ekle'));
    await settle();

    final canvas = tester.getRect(find.byType(ShotCanvas));
    Offset at(double x, double y) =>
        canvas.topLeft + Offset(canvas.width * x, canvas.height * y);
    final title = state().shot!.layers.last;
    await tester.dragFrom(at(title.x, title.y), Offset(0, canvas.height * 0.1));
    await settle();
    expect(state().layer!.y, closeTo(title.y + 0.1, 0.02));
    expect(state().layer!.x, 0.5, reason: 'snaps to the middle');

    await tester.enterText(
      find.widgetWithText(TextField, 'Başlığını yaz'),
      'Yeni başlık',
    );
    await settle();
    expect(state().layer!.text, 'Yeni başlık');

    await tester.tapAt(at(0.5, 0.7));
    await tester.pump(const Duration(milliseconds: 400));
    expect(state().layer!.kind, LayerKind.phone);
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await settle();
    expect(state().shot!.layers.map((l) => l.kind), [LayerKind.text]);
    expect(find.text('Telefon'), findsOneWidget, reason: 'only the button');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  test('a design survives the database', () {
    final shot = buildShot(
      id: 'a',
      language: VideoLanguage.tr,
      layout: ShotLayout.tilted,
      background: const ShotBackground(color: 0xFF102030),
      textColor: 0xFFFFFFFF,
      title: 'Başlık',
      subtitle: 'Alt',
      media: 'a.mp4',
      second: 1.5,
    );
    expect(
      Shot.fromRow({
        'id': 'a',
        'position': 0.0,
        'language': 'tr',
        'design': shot.design,
      }),
      shot,
    );
    expect(MediaKind.speech.isAudio, isTrue);
  });
}

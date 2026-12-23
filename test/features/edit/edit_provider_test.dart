import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reji/core/models/timeline.dart';
import 'package:reji/core/services/storage_service.dart';
import 'package:reji/features/edit/repo/edit_provider.dart';
import 'package:reji/features/edit/repo/edit_state.dart';
import 'package:reji/features/edit/services/i_media_service.dart';

import '../../helpers/fake_recorder.dart';
import '../../helpers/fake_studio.dart';
import '../../helpers/test_storage.dart';

class _FakeMedia implements IMediaService {
  List<String> picked = [];

  @override
  Future<String?> thumbnail(MediaItem item) async => null;

  @override
  Future<List<String>> pick() async => picked;

  @override
  Future<MediaItem?> keep(
    int projectId,
    String path,
    Set<String> takenNames,
  ) async => switch (path.split('.').last) {
    'm4a' => MediaItem(
      name: path,
      kind: MediaKind.audio,
      path: '/kept/$path',
      length: const Duration(seconds: 3),
    ),
    'png' => MediaItem(name: path, kind: MediaKind.image, path: '/kept/$path'),
    _ => null,
  };
}

void main() {
  late StorageService storage;
  late _FakeMedia files;
  late ProviderContainer container;
  final provider = editProvider(1);

  EditState state() => container.read(provider);
  EditNotifier notifier() => container.read(provider.notifier);

  setUp(() async {
    storage = await sampleStorage();
    await addSampleEdit(storage);
    final db = await storage.database;
    for (final (id, start, end) in [('n1', 1.0, 2.0), ('n2', 3.0, 5.0)]) {
      await db.insert('clips', {
        'project_id': 1,
        'id': id,
        'track': 'narration',
        'label': 'Merhaba',
        'start_at': start,
        'end_at': end,
        'media_start': 0.0,
        'language': 'tr',
        'media': 'ses.wav',
      });
    }
    files = _FakeMedia();
    container = ProviderContainer(
      overrides: [
        ...FakeSound().asOverrides,
        storageServiceProvider.overrideWithValue(storage),
        FakeRecorder().asOverride,
        mediaServiceProvider.overrideWithValue(files),
      ],
    );
    container.listen(provider, (_, _) {});
    await notifier().load();
  });

  tearDown(() async {
    await pumpEventQueue();
    container.dispose();
    await storage.close();
  });

  test('replaces the draft voice and stops before the next one', () async {
    notifier().select('n1');
    files.picked = ['ben.m4a'];
    expect(await notifier().useOwnVoice(), isTrue);
    final clip = state().clips.firstWhere((clip) => clip.id == 'n1');
    expect((clip.mediaName, clip.start, clip.end), ('ben.m4a', 1, 3));

    await pumpEventQueue();
    final db = await storage.database;
    final rows = await db.query('clips', where: "id = 'n1'");
    expect(rows.single['media'], 'ben.m4a');

    files.picked = ['resim.png'];
    expect(await notifier().useOwnVoice(), isFalse);
  });

  test('imports files and adds them to the video', () async {
    files.picked = ['resim.png', 'belge.pdf', 'sarki.m4a'];
    expect(await notifier().importMedia(), isFalse, reason: 'a PDF is left');
    MediaItem media(String name) =>
        state().media.firstWhere((item) => item.name == name);

    notifier().addToVideo(media('resim.png'));
    expect(state().selected!.track, TimelineTrack.video);
    expect((state().selected!.start, state().selected!.end), (15, 18));

    notifier().addToVideo(media('sarki.m4a'));
    expect(state().selected!.track, TimelineTrack.music);
    notifier().change(state().selected!.copyWith(volume: 0.6));
    await pumpEventQueue();
    await notifier().load();
    expect(state().selected!.volume, 0.6);
  });
}

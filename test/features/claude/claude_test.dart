import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:reji/core/models/video_brief.dart';
import 'package:reji/core/services/storage_service.dart';
import 'package:reji/features/claude/repo/claude_provider.dart';
import 'package:reji/features/claude/repo/claude_state.dart';
import 'package:reji/features/claude/services/bridge_service.dart';
import 'package:reji/features/claude/services/claude_service.dart';
import 'package:reji/features/claude/services/i_claude_service.dart';
import 'package:reji/features/production/repo/production_provider.dart';
import 'package:reji/features/production/services/voice_service.dart';
import 'package:reji/features/settings/repo/settings_provider.dart';
import 'package:reji/features/settings/repo/settings_state.dart';
import 'package:reji_core/reji_core.dart';

import '../../helpers/fake_claude.dart';
import '../../helpers/fake_recorder.dart';
import '../../helpers/fake_studio.dart';
import '../../helpers/test_storage.dart';

class _FakePaths extends PathProviderPlatform {
  _FakePaths(this.support);

  final String support;

  @override
  Future<String?> getApplicationSupportPath() async => support;
}

void main() {
  late ProviderContainer container;
  late StorageService storage;
  late FakeClaude claude;
  late FakeRecorder recorder;
  late FakeRender render;
  late FakeSound sound;
  late Directory support;

  setUp(() async {
    storage = await sampleStorage();
    claude = FakeClaude();
    recorder = FakeRecorder();
    render = FakeRender();
    sound = FakeSound();
    support = Directory.systemTemp.createTempSync('reji_support');
    PathProviderPlatform.instance = _FakePaths(support.path);
    container = ProviderContainer(
      overrides: [
        storageOverride(storage),
        claude.asOverride,
        recorder.asOverride,
        render.asOverride,
        ...sound.asOverrides,
      ],
    );
  });
  tearDown(() async {
    container.dispose();
    await storage.close();
    support.deleteSync(recursive: true);
  });

  Future<(int, Map<String, dynamic>)> call(
    String tool, [
    Map<String, dynamic> arguments = const {},
  ]) async {
    final (status, body) = await container.read(claudeProvider.notifier).handle(
      Bridge.callPath,
      {'tool': tool, 'arguments': arguments},
    );
    return (status, jsonDecode(jsonEncode(body)) as Map<String, dynamic>);
  }

  test('lists projects and returns the brief', () async {
    final (_, list) = await call(BridgeTool.listProjects);
    expect(list['projects'], hasLength(6));

    final (_, project) = await call(BridgeTool.getProject, {'project_id': 1});
    expect(project['app']['path'], '/copy/1');
    expect(project['app']['original_path'], '/Users/me/Projects/damla');
    expect(project['app']['platforms'], ['iOS', 'Android']);
    expect(project['brief']['language'], 'both');
  });

  test('hides the folder when reading code is not allowed', () async {
    await container
        .read(settingsProvider.notifier)
        .setPermission(ClaudePermission.readCode, false);
    final (_, project) = await call(BridgeTool.getProject, {'project_id': 1});
    expect(project['app']['path'], isNull);
    expect(project['permissions']['read_code'], isFalse);
  });

  test('shows steps on the open screen', () async {
    container.listen(productionProvider(1), (_, _) {});
    final (status, _) = await call(BridgeTool.setStep, {
      'project_id': 1,
      'step': 'inspect',
      'status': 'active',
      'detail': 'Kod okunuyor',
    });
    await pumpEventQueue();
    expect(status, 200);
    final step = container.read(productionProvider(1)).activeStep;
    expect(step?.stage, ProductionStage.inspect);
    expect(step?.detail, 'Kod okunuyor');
  });

  test('delivers messages once while Claude is working', () async {
    final notifier = container.read(claudeProvider.notifier);
    await notifier.resume(1);
    claude.emit(const ClaudeStarted('s1'));
    await notifier.send(1, 'Koyu temayı da çek');
    expect(claude.requests, hasLength(1));

    final arguments = {'project_id': 1, 'message': 'Senaryo hazır'};
    final (_, first) = await call(BridgeTool.logActivity, arguments);
    expect(first, {
      'paused': false,
      'user_messages': ['Koyu temayı da çek'],
    });
    final (_, second) = await call(BridgeTool.readMessages, {'project_id': 1});
    expect(second['user_messages'], isEmpty);

    claude.finish();
    await pumpEventQueue();
    expect(claude.requests, hasLength(1));
    expect(container.read(claudeProvider).running, isEmpty);
  });

  test('continues the conversation with a message', () async {
    final notifier = container.read(claudeProvider.notifier);
    container.listen(productionProvider(1), (_, _) {});
    await notifier.resume(1);
    expect(claude.requests.single.sessionId, isNull);
    expect(claude.requests.single.prompt, contains('project_id: 1'));
    expect(claude.requests.single.folder, '/copy/1');
    expect(claude.requests.single.canEditCopy, isTrue);
    claude
      ..emit(const ClaudeStarted('s1'))
      ..emit(const ClaudeAnswered('Senaryo uygun mu?'))
      ..finish();
    await pumpEventQueue();
    expect(
      container.read(productionProvider(1)).activity.last.message,
      'Senaryo uygun mu?',
    );

    await notifier.send(1, 'Uygun');
    expect(claude.requests.last.sessionId, 's1');
    expect(claude.requests.last.prompt, 'Uygun');
  });

  test('saves a recorded scene as a clip', () async {
    container.listen(productionProvider(1), (_, _) {});
    final (built, _) = await call(BridgeTool.buildDemo, {'project_id': 1});
    expect(built, 200);
    expect(recorder.built, [1]);

    final scene = {'project_id': 1, 'scene': 'sohbet', 'language': 'tr'};
    final (_, result) = await call(BridgeTool.recordScene, scene);
    await call(BridgeTool.recordScene, scene);
    await pumpEventQueue();
    expect(result['seconds'], 6.5);
    expect(result['sheet'], '.reji/sohbet.jpg');
    final clips = container.read(productionProvider(1)).clips;
    expect(clips.single.path, '/clips/sohbet.mp4');
  });

  test('tells Claude why a build failed', () async {
    recorder.error = 'lib/reji_demo.dart:3: Error';
    final (status, result) = await call(BridgeTool.buildDemo, {
      'project_id': 1,
    });
    expect(status, 422);
    expect(result['error'], contains('reji_demo.dart:3'));
  });

  test('does not record without the permission', () async {
    await container
        .read(settingsProvider.notifier)
        .setPermission(ClaudePermission.useSimulator, false);
    final (status, _) = await call(BridgeTool.buildDemo, {'project_id': 1});
    expect(status, 422);
    expect(recorder.built, isEmpty);

    await container.read(claudeProvider.notifier).resume(1);
    expect(claude.requests.single.canEditCopy, isFalse);
  });

  test('does not run on the original when the copy fails', () async {
    recorder.error = 'rsync failed';
    await container.read(claudeProvider.notifier).resume(1);
    expect(claude.requests, isEmpty);
    final state = container.read(claudeProvider);
    expect(state.failures[1]?.message, contains('rsync failed'));
    expect(state.running, isEmpty);
  });

  test('answers a message that arrived too late for the turn', () async {
    final notifier = container.read(claudeProvider.notifier);
    await notifier.resume(1);
    claude.emit(const ClaudeStarted('s1'));
    await notifier.send(1, 'Bir şey daha');
    claude.finish();
    await pumpEventQueue();
    expect(claude.requests.last.prompt, 'Bir şey daha');
    expect(container.read(claudeProvider).running, {1});
  });

  test('stops Claude and remembers it', () async {
    final notifier = container.read(claudeProvider.notifier);
    await notifier.resume(1);
    await notifier.stop(1);
    expect(claude.stopped, 1);
    expect(container.read(claudeProvider).running, isEmpty);
    final (_, updates) = await call(BridgeTool.readMessages, {'project_id': 1});
    expect(updates['paused'], isTrue);
  });

  test('starts over when the conversation is gone', () async {
    final notifier = container.read(claudeProvider.notifier);
    await notifier.resume(1);
    claude
      ..emit(const ClaudeStarted('s1'))
      ..finish();
    await pumpEventQueue();
    await notifier.resume(1);
    claude
      ..emit(const ClaudeFailed(ClaudeError.noSession))
      ..finish();
    await pumpEventQueue();
    expect(claude.requests, hasLength(3));
    expect(claude.requests.last.sessionId, isNull);
  });

  test('explains a missing login', () async {
    await container.read(claudeProvider.notifier).resume(1);
    claude
      ..emit(ClaudeService.failure('Not logged in · Please run /login'))
      ..finish();
    await pumpEventQueue();
    final state = container.read(claudeProvider);
    expect(state.failures[1]?.message, contains('giriş yap'));
    expect(state.running, isEmpty);
  });

  test('reads the output of Claude Code', () {
    final started = ClaudeService.parse(
      '{"type":"system","subtype":"init","session_id":"s1"}',
    );
    expect((started.single as ClaudeStarted).sessionId, 's1');
    final alone = ClaudeService.parse(
      '{"type":"system","subtype":"init","session_id":"s1",'
      '"mcp_servers":[{"name":"reji","status":"failed"}]}',
    );
    expect((alone.last as ClaudeFailed).error, ClaudeError.noBridge);
    final answered = ClaudeService.parse(
      '{"type":"result","is_error":false,"result":"Bitti"}',
    );
    expect((answered.single as ClaudeAnswered).text, 'Bitti');
    final failed = ClaudeService.parse(
      '{"type":"result","is_error":true,'
      '"errors":["No conversation found with session ID: x"]}',
    );
    expect((failed.single as ClaudeFailed).error, ClaudeError.noSession);
    expect(ClaudeService.parse('{"type":"assistant"}'), isEmpty);
    expect(ClaudeService.parse('not json'), isEmpty);
  });

  test('follows what Claude does', () async {
    final edit = ClaudeService.parse(
      '{"type":"assistant","message":{"content":[{"type":"text","text":"x"},'
      '{"type":"tool_use","id":"t1","name":"Edit","input":'
      '{"file_path":"/copy/lib/main.dart","new_string":"void main() {}"}}]}}',
    );
    final end = ClaudeService.parse(
      '{"type":"user","message":{"content":'
      '[{"type":"tool_result","tool_use_id":"t1","content":"ok"}]}}',
    );
    final notifier = container.read(claudeProvider.notifier);
    await notifier.resume(1);
    List<ClaudeAction>? actions() => container.read(claudeProvider).actions[1];

    claude.emit(edit.single);
    await pumpEventQueue();
    expect(actions()!.single.target, 'main.dart');
    expect(actions()!.single.code, 'void main() {}');
    expect(actions()!.single.endedAt, isNull);

    claude.emit(end.single);
    await pumpEventQueue();
    expect(actions()!.single.endedAt, isNotNull);

    for (var i = 0; i < 9; i++) {
      claude.emit(ClaudeActed('r$i', ClaudeWork.read, target: '$i.dart'));
    }
    await pumpEventQueue();
    expect(actions(), hasLength(5));
    expect(actions()!.last.target, '8.dart');

    claude.finish();
    await pumpEventQueue();
    expect(actions(), isNull);
  });

  test('edits the timeline', () async {
    await addSampleEdit(storage);
    final (_, added) = await call(BridgeTool.addClip, {
      'project_id': 1,
      'track': 'text',
      'text': 'Tek mesaj at',
      'start': 5,
      'end': 8.5,
      'language': 'tr',
    });
    final id = added['clip_id'];
    expect(added['timeline'], hasLength(5));

    final (_, moved) = await call(BridgeTool.updateClip, {
      'project_id': 1,
      'clip_id': 'v2',
      'end': 12,
      'media_start': 2,
      'background': '#6A4BE0',
    });
    expect(
      (moved['timeline'] as List).firstWhere((clip) => clip['id'] == 'v2'),
      {
        'id': 'v2',
        'track': 'video',
        'media': 'sohbet.mp4',
        'start': 5,
        'end': 12,
        'media_start': 2,
        'background': '#6a4be0',
        'language': 'both',
      },
    );
    final rows = await (await storage.database).query('projects');
    expect(rows.first['duration_ms'], 12000);

    await call(BridgeTool.removeClip, {'project_id': 1, 'clip_id': id});
    final (_, after) = await call(BridgeTool.getTimeline, {'project_id': 1});
    expect(after['timeline'], hasLength(4));
  });

  test('explains why a clip does not fit', () async {
    await addSampleEdit(storage);
    Future<String> problem(Map<String, dynamic> arguments) async {
      final (status, body) = await call(
        arguments.containsKey('clip_id')
            ? BridgeTool.updateClip
            : BridgeTool.addClip,
        {'project_id': 1, ...arguments},
      );
      expect(status, 422);
      return body['error'] as String;
    }

    const video = {'track': 'video', 'start': 15, 'end': 20};
    expect(await problem({...video, 'media': 'yok.mp4'}), contains('giris'));
    expect(
      await problem({...video, 'media': 'giris.mp4', 'media_start': 6}),
      contains('too short'),
    );
    expect(
      await problem({...video, 'media': 'giris.mp4', 'start': 14}),
      contains('Overlaps with clip v2'),
    );
    expect(await problem({'clip_id': 'v1', 'end': 0}), contains('end must'));
    expect(await problem({'clip_id': 'v1', 'text': 'x'}), contains('no text'));
    expect(await problem({'clip_id': 'v1', 'start': 'a'}), contains('number'));
    expect(
      await problem({'clip_id': 'v1', 'background': 'red'}),
      contains('#RRGGBB'),
    );
    expect(await problem({'clip_id': 'yok', 'end': 3}), contains('no clip'));
  });

  test('adds transitions, voice and music', () async {
    await addSampleEdit(storage);
    final (bad, _) = await call(BridgeTool.addTransition, {
      'project_id': 1,
      'at': 7,
      'kind': 'fade',
    });
    expect(bad, 422);
    final (_, transition) = await call(BridgeTool.addTransition, {
      'project_id': 1,
      'at': 5,
      'kind': 'slide',
    });
    expect(
      (transition['timeline'] as List).where((c) => c['kind'] == 'slide'),
      hasLength(1),
    );

    final speech = {
      'project_id': 1,
      'text': 'Merhaba',
      'start': 1,
      'language': 'tr',
    };
    final (_, voice) = await call(BridgeTool.addNarration, speech);
    expect(voice['seconds'], 2);
    expect(sound.spoken, ['Merhaba']);
    final (overlap, why) = await call(BridgeTool.addNarration, speech);
    expect(overlap, 422);
    expect(why['error'], contains('2.0 seconds long'));
    expect(
      Directory('${support.path}/projects/1/sounds').listSync(),
      hasLength(1),
      reason: 'the unused voice is deleted',
    );

    final (_, music) = await call(BridgeTool.addMusic, {
      'project_id': 1,
      'mood': 'warm',
    });
    final song = (music['timeline'] as List).firstWhere(
      (clip) => clip['track'] == 'music',
    );
    expect((song['end'], song['volume']), (15, 0.25));

    await container.read(settingsProvider.notifier).setVoice(VoiceOption.off);
    final (off, _) = await call(BridgeTool.addNarration, {
      ...speech,
      'start': 8,
    });
    expect(off, 422);
  });

  test('makes store images that can be edited', () async {
    await addSampleEdit(storage);
    final shot = {
      'project_id': 1,
      'media': 'sohbet.mp4',
      'second': 4,
      'text': 'Tek mesaj at',
      'subtitle': 'Gerisi kolay',
      'layout': 'tilted',
      'background': '#6A4BE0',
      'language': 'tr',
    };
    final (code, first) = await call(BridgeTool.addShot, shot);
    expect(code, 200, reason: '$first');
    final id = (first as Map)['shot_id'];

    final (_, _) = await call(BridgeTool.addShot, {
      ...shot,
      'shot_id': id,
      'text': 'Bir mesaj yeter',
    });
    final (_, project) = await call(BridgeTool.getProject, {'project_id': 1});
    expect((project as Map)['store_images'], [
      {
        'shot_id': id,
        'language': 'tr',
        'texts': ['Bir mesaj yeter', 'Gerisi kolay'],
      },
    ]);

    for (final wrong in [
      {'second': 99},
      {'layout': 'x'},
      {'background': 'mor'},
      {'shot_id': 'yok'},
      {'media': '../x'},
    ]) {
      final (code, _) = await call(BridgeTool.addShot, {...shot, ...wrong});
      expect(code, 422, reason: '$wrong');
    }
    final (removed, _) = await call(BridgeTool.removeShot, {
      'project_id': 1,
      'shot_id': id,
    });
    expect(removed, 200);
  });

  test('picks a voice for the language', () {
    const list = '''
Samantha (İngilizce (ABD)) en_US    # Hello!
Yelda (Türkçe (Türkiye)) tr_TR    # Merhaba
Cem (Premium)       tr_TR    # Merhaba''';
    expect(VoiceService.pickVoice(list, VideoLanguage.tr), 'Cem (Premium)');
    expect(
      VoiceService.pickVoice(list, VideoLanguage.en),
      startsWith('Samantha'),
    );
    expect(VoiceService.pickVoice('', VideoLanguage.tr), isNull);
  });

  test('rejects unknown projects, steps and tools', () async {
    expect((await call(BridgeTool.getProject, {'project_id': 99})).$1, 422);
    expect((await call(BridgeTool.getProject)).$1, 422);
    expect((await call('drop_tables', {'project_id': 1})).$1, 422);
    final (status, _) = await call(BridgeTool.setStep, {
      'project_id': 1,
      'step': 'dance',
      'status': 'done',
      'detail': 'x',
    });
    expect(status, 422);
  });

  test('answers only the bridge', () async {
    final bridge = BridgeService(port: 0);
    addTearDown(bridge.stop);
    expect(await bridge.start((_, body) async => (200, body)), isTrue);
    expect(
      await BridgeService(port: bridge.port!).start((_, _) async => (200, {})),
      isFalse,
    );
    final client = HttpClient();
    addTearDown(client.close);

    Future<int> post(Map<String, String> headers, [String body = '{}']) async {
      final request = await client.postUrl(
        Uri.parse('http://127.0.0.1:${bridge.port}${Bridge.callPath}'),
      );
      headers.forEach(request.headers.set);
      request.contentLength = body.length;
      request.write(body);
      final response = await request.close();
      await response.drain<void>();
      return response.statusCode;
    }

    const allowed = {Bridge.header: Bridge.version};
    expect(await post(allowed), 200);
    expect(await post(const {}), 403);
    expect(await post({...allowed, 'origin': 'https://example.com'}), 403);
    expect(await post({...allowed, 'host': 'example.com'}), 403);
    expect(await post(allowed, 'bozuk'), 400);
  });
}

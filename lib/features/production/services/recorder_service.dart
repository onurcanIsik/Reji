import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../../../core/constants/new_video_strings.dart';
import '../../../core/models/timeline.dart';
import '../../../core/services/i_program_service.dart';
import '../../../core/services/project_folder.dart';
import 'i_recorder_service.dart';

class RecorderService implements IRecorderService {
  RecorderService(this._programs);

  static const _device = 'Reji';
  static const _demo = 'lib/reji_demo.dart';
  static const _helper = 'lib/reji_scene.dart';
  static const _launchTimeout = Duration(seconds: 40);
  static const _sceneTimeout = Duration(seconds: 90);

  final IProgramService _programs;
  final _processes = <int, Set<Process>>{};
  final _stopped = <int>{};
  Future<void> _queue = Future.value();
  String? _deviceId;

  Future<String> _copy(int projectId) async =>
      p.join((await projectFolder(projectId)).path, 'app');

  @override
  Future<String> prepare(int projectId, String source) async {
    _stopped.remove(projectId);
    if (!Directory(source).existsSync()) {
      throw const RecorderException(NewVideoStrings.missingFolder);
    }
    final copy = await _copy(projectId);
    await Directory(copy).create(recursive: true);
    // Newer files in the copy are Claude's and stay.
    await _run(projectId, 'rsync', [
      '-a',
      '--update',
      for (final name in const [
        '.git',
        '.dart_tool',
        '.idea',
        '/build',
        'Pods',
        '.symlinks',
      ])
        '--exclude=$name',
      '$source/',
      '$copy/',
    ]);
    final helper = await rootBundle.loadString(
      'assets/templates/reji_scene.dart.txt',
    );
    final target = File(p.join(copy, _helper));
    await target.parent.create(recursive: true);
    await target.writeAsString(helper);
    return copy;
  }

  @override
  Future<void> build(int projectId) => _exclusive(projectId, () async {
    final copy = await _copy(projectId);
    if (!File(p.join(copy, _demo)).existsSync()) {
      throw const RecorderException('Write $_demo first.');
    }
    await _run(projectId, 'flutter', const [
      'build',
      'ios',
      '--simulator',
      '--debug',
      '--target=$_demo',
    ], folder: copy);
    final device = await _boot(projectId);
    await _simctl(projectId, ['install', device, _app(copy).path]);
  });

  @override
  Future<Recording> record(int projectId, String scene, String language) =>
      _exclusive(projectId, () async {
        if (!RegExp(r'^[a-z0-9_-]{1,40}$').hasMatch(scene)) {
          throw const RecorderException(
            'Scene names use a-z, 0-9, - and _ and have at most 40 letters.',
          );
        }
        final copy = await _copy(projectId);
        final device = await _boot(projectId);
        final app = _app(copy);
        final bundle = await _run(projectId, 'plutil', [
          '-extract',
          'CFBundleIdentifier',
          'raw',
          p.join(app.path, 'Info.plist'),
        ]);
        // The simulator is shared, so another project's app may be missing.
        await _simctl(projectId, ['install', device, app.path]);
        await _simctl(projectId, ['privacy', device, 'grant', 'all', bundle]);

        final data = await _simctl(projectId, [
          'get_app_container',
          device,
          bundle,
          'data',
        ]);
        final signals = Directory(p.join(data, 'tmp', 'reji'));
        if (signals.existsSync()) await signals.delete(recursive: true);
        await signals.create(recursive: true);
        File signal(String name) => File(p.join(signals.path, name));
        await signal('scene').writeAsString(scene);

        await _simctl(projectId, [
          'launch',
          '--terminate-running-process',
          device,
          bundle,
          '-AppleLanguages',
          '($language)',
          '-AppleLocale',
          language == 'tr' ? 'tr_TR' : 'en_US',
        ]);
        await _wait(projectId, signal, 'ready', _launchTimeout);

        final clips = Directory(
          p.join((await projectFolder(projectId)).path, 'clips'),
        );
        await clips.create(recursive: true);
        final raw = p.join(clips.path, '.$scene.mov');
        final recorder = await _start(projectId, 'xcrun', [
          'simctl',
          'io',
          device,
          'recordVideo',
          '--codec=h264',
          '--force',
          raw,
        ]);
        final started = Completer<void>();
        unawaited(recorder.stdout.drain<void>());
        recorder.stderr.transform(utf8.decoder).listen((text) {
          if (text.contains('Recording started') && !started.isCompleted) {
            started.complete();
          }
        });
        try {
          await started.future.timeout(
            const Duration(seconds: 15),
            onTimeout: () =>
                throw const RecorderException('The recording did not start.'),
          );
          await signal('go').writeAsString('');
          await _wait(projectId, signal, 'done', _sceneTimeout);
          await Future<void>.delayed(const Duration(milliseconds: 300));
        } finally {
          recorder.kill(ProcessSignal.sigint);
          await recorder.exitCode;
          unawaited(
            _simctl(projectId, [
              'terminate',
              device,
              bundle,
            ]).then((_) {}, onError: (_) {}),
          );
        }
        return _finish(projectId, copy, raw, clips.path, scene);
      });

  /// The simulator records at an uneven frame rate, which editing cannot use.
  Future<Recording> _finish(
    int projectId,
    String copy,
    String raw,
    String clips,
    String scene,
  ) async {
    final clip = p.join(clips, '$scene.mp4');
    await _run(projectId, 'ffmpeg', [
      '-v',
      'error',
      '-y',
      '-i',
      raw,
      '-vf',
      'fps=30',
      '-c:v',
      'libx264',
      '-crf',
      '16',
      '-pix_fmt',
      'yuv420p',
      '-movflags',
      '+faststart',
      clip,
    ]);
    await File(raw).delete();
    final seconds = double.parse(
      await _run(projectId, 'ffprobe', [
        '-v',
        'error',
        '-show_entries',
        'format=duration',
        '-of',
        'csv=p=0',
        clip,
      ]),
    );
    final sheet = p.join('.reji', '$scene.jpg');
    await Directory(p.join(copy, '.reji')).create(recursive: true);
    await _run(projectId, 'ffmpeg', [
      '-v',
      'error',
      '-y',
      '-i',
      clip,
      '-vf',
      'fps=1,scale=240:-2,tile=5x${(seconds / 5).ceil().clamp(1, 20)}',
      '-frames:v',
      '1',
      p.join(copy, sheet),
    ]);
    return Recording(
      MediaItem(
        name: '$scene.mp4',
        kind: MediaKind.recording,
        path: clip,
        length: Duration(milliseconds: (seconds * 1000).round()),
      ),
      sheet,
    );
  }

  Directory _app(String copy) {
    final folder = Directory(p.join(copy, 'build', 'ios', 'iphonesimulator'));
    final app = folder.existsSync()
        ? folder
              .listSync()
              .whereType<Directory>()
              .where((entry) => entry.path.endsWith('.app'))
              .firstOrNull
        : null;
    if (app == null) throw const RecorderException('Build the demo first.');
    return app;
  }

  Future<void> _wait(
    int projectId,
    File Function(String) signal,
    String name,
    Duration timeout,
  ) async {
    final end = DateTime.now().add(timeout);
    while (!signal(name).existsSync()) {
      _checkStopped(projectId);
      if (signal('error').existsSync()) {
        throw RecorderException(await signal('error').readAsString());
      }
      if (DateTime.now().isAfter(end)) {
        throw RecorderException(
          name == 'ready'
              ? 'The app did not start. main() in $_demo has to call '
                    'playScenes and startApp has to return.'
              : 'The scene took longer than ${timeout.inSeconds} seconds.',
        );
      }
      await Future<void>.delayed(const Duration(milliseconds: 60));
    }
  }

  /// Reji uses its own simulator and leaves the user's alone.
  Future<String> _boot(int projectId) async {
    final id = _deviceId ??= await _findDevice(projectId);
    await _simctl(projectId, ['bootstatus', id, '-b']);
    await _simctl(projectId, [
      'status_bar',
      id,
      'override',
      '--time',
      '9:41',
      '--batteryState',
      'charged',
      '--batteryLevel',
      '100',
      '--cellularBars',
      '4',
      '--wifiBars',
      '3',
    ]);
    // Hides the tip that covers the keyboard the first time.
    await _simctl(projectId, [
      'spawn',
      id,
      'defaults',
      'write',
      'com.apple.keyboard.preferences',
      'DidShowContinuousPathIntroduction',
      '-bool',
      'true',
    ]);
    return id;
  }

  Future<String> _findDevice(int projectId) async {
    final list = jsonDecode(
      await _simctl(projectId, ['list', '-j', 'devices', 'available']),
    );
    for (final devices in ((list as Map)['devices'] as Map).values) {
      for (final device in devices as List) {
        if ((device as Map)['name'] == _device) return device['udid'] as String;
      }
    }
    final types = jsonDecode(
      await _simctl(projectId, ['list', '-j', 'devicetypes']),
    );
    final model = RegExp(r'^iPhone (\d+) Pro$');
    final phones = [
      for (final type in (types as Map)['devicetypes'] as List)
        if (model.firstMatch((type as Map)['name'] as String) case final match?)
          (int.parse(match[1]!), type['identifier'] as String),
    ]..sort((a, b) => b.$1.compareTo(a.$1));
    for (final (_, type) in phones) {
      try {
        return await _simctl(projectId, ['create', _device, type]);
      } on RecorderException {
        // This model has no installed runtime.
      }
    }
    throw const RecorderException(
      'No iOS simulator runtime is installed. Ask the user to add one in '
      'Xcode, Settings, Components.',
    );
  }

  @override
  void stop(int projectId) {
    _stopped.add(projectId);
    for (final process in {...?_processes[projectId]}) {
      process.kill();
    }
  }

  @override
  Future<void> rest() async {
    final id = _deviceId;
    if (id == null) return;
    await Process.start('xcrun', [
      'simctl',
      'shutdown',
      id,
    ], mode: ProcessStartMode.detached);
  }

  @override
  Future<void> discard(int projectId) async {
    stop(projectId);
    final folder = await projectFolder(projectId);
    try {
      if (folder.existsSync()) await folder.delete(recursive: true);
    } on FileSystemException {
      return;
    }
  }

  void _checkStopped(int projectId) {
    if (_stopped.contains(projectId)) {
      throw const RecorderException('The user stopped the production.');
    }
  }

  /// There is one simulator, so projects wait for each other.
  Future<T> _exclusive<T>(int projectId, Future<T> Function() action) {
    final result = _queue.then((_) {
      _checkStopped(projectId);
      return action();
    });
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<String> _simctl(int projectId, List<String> arguments) =>
      _run(projectId, 'xcrun', ['simctl', ...arguments]);

  Future<String> _run(
    int projectId,
    String command,
    List<String> arguments, {
    String? folder,
  }) async {
    final process = await _start(projectId, command, arguments, folder: folder);
    unawaited(process.stdin.close());
    final (output, errors, code) = await (
      process.stdout.transform(const Utf8Decoder(allowMalformed: true)).join(),
      process.stderr.transform(const Utf8Decoder(allowMalformed: true)).join(),
      process.exitCode,
    ).wait;
    _checkStopped(projectId);
    if (code == 0) return output.trim();
    final lines = '$output\n$errors'.trim().split('\n');
    final last = lines.length > 60 ? lines.sublist(lines.length - 60) : lines;
    throw RecorderException(
      '$command ${arguments.firstOrNull} failed:\n${last.join('\n')}',
    );
  }

  Future<Process> _start(
    int projectId,
    String command,
    List<String> arguments, {
    String? folder,
  }) async {
    final program = await _programs.find(command);
    if (program == null) {
      throw RecorderException(
        '$command is not installed. Ask the user to install it.',
      );
    }
    final process = await Process.start(
      program,
      arguments,
      workingDirectory: folder,
      environment: await _programs.environment,
      includeParentEnvironment: false,
    );
    final running = _processes.putIfAbsent(projectId, () => {})..add(process);
    unawaited(process.exitCode.then((_) => running.remove(process)));
    return process;
  }
}

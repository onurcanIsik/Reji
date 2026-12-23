import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/models/video_brief.dart';
import '../../../core/services/i_program_service.dart';
import 'i_voice_service.dart';

/// Runs VoxCPM2 in a Python process of its own.
class NaturalVoiceService implements INaturalVoiceService {
  NaturalVoiceService(this._programs);

  final IProgramService _programs;

  static const _script = 'assets/voice/reji_voice.py';
  static const _modelBytes = 3230000000;

  /// The model needs a lot of memory, so it does not stay longer than this.
  static const _idle = Duration(seconds: 45);

  /// Everything is fixed, so that the voice works the same on every Mac.
  static const _command = [
    ...['run', '--no-project', '--python', '3.12'],
    ...['--exclude-newer', '2026-12-22T00:00:00Z'],
    ...['--with', 'mlx-audio==0.6.13', '--with', 'soundfile'],
    'python',
  ];

  static const _references = {
    VideoLanguage.tr:
        'Merhaba, hoş geldin! Bugün sana çok seveceğin yeni bir uygulamadan '
        'bahsetmek istiyorum.',
    VideoLanguage.en:
        "Hi there, welcome! Today I want to show you a new app that you're "
        'really going to love.',
  };

  Process? _process;
  StreamIterator<String>? _answers;
  String _errors = '';
  Timer? _timer;
  Future<void> _queue = Future.value();

  Future<String> get _folder async =>
      p.join((await getApplicationSupportDirectory()).path, 'voice');

  Future<String> get _model async => p.join(await _folder, 'VoxCPM2-8bit');

  @override
  Future<bool> get isSupported async => Abi.current() == Abi.macosArm64;

  @override
  Future<bool> get hasTools async => await _programs.find('uv') != null;

  @override
  Future<bool> get isInstalled async =>
      File(p.join(await _model, '.complete')).existsSync();

  @override
  Stream<double> install() {
    final progress = StreamController<double>();
    Timer? timer;

    progress
      ..onListen = () async {
        try {
          final model = Directory(await _model);
          await model.create(recursive: true);
          timer = Timer.periodic(const Duration(seconds: 1), (_) async {
            final size = await _sizeOf(model);
            if (!progress.isClosed) {
              progress.add((size / _modelBytes).clamp(0, 0.99));
            }
          });
          await _ask({'command': 'install'}, isOnline: true);
          _close();
          progress.add(1);
        } on ProgramException catch (error) {
          progress.addError(error);
        } on IOException catch (error) {
          progress.addError(ProgramException('$error'));
        } finally {
          timer?.cancel();
          await progress.close();
        }
      }
      ..onCancel = () {
        timer?.cancel();
        stop();
      };
    return progress.stream;
  }

  static Future<int> _sizeOf(Directory folder) async {
    var size = 0;
    try {
      await for (final file in folder.list(recursive: true)) {
        if (file is File) size += (await file.stat()).size;
      }
    } on FileSystemException {
      // Files move while they are downloaded.
    }
    return size;
  }

  @override
  Future<void> speak(
    String text,
    VideoLanguage language,
    String output, {
    VoiceCharacter character = VoiceCharacter.defne,
  }) async {
    final folder = await _folder;
    final raw = '$output.raw.wav';
    try {
      await _ask({
        'command': 'speak',
        'text': text,
        'output': raw,
        'reference': p.join(folder, '${character.name}-${language.name}.wav'),
        'reference_text': _references[language],
        'instruct': character.description,
      });
      await _programs.run('ffmpeg', [
        ...['-v', 'error', '-y', '-i', raw],
        '-af',
        // Clean low end, a little presence and even loudness.
        'silenceremove=start_periods=1:start_threshold=-50dB,'
            'areverse,silenceremove=start_periods=1:start_threshold=-50dB,'
            'areverse,highpass=f=70,equalizer=f=4200:t=q:w=1.2:g=2,'
            'acompressor=threshold=-20dB:ratio=2.5:attack=8:release=120,'
            'loudnorm=I=-14:TP=-1.5,apad=pad_dur=0.08',
        ...['-ar', '48000', '-ac', '1', output],
      ]);
    } finally {
      if (File(raw).existsSync()) await File(raw).delete();
    }
  }

  /// One request at a time.
  Future<void> _ask(Map<String, Object?> request, {bool isOnline = false}) {
    final answer = _queue.then((_) => _send(request, isOnline: isOnline));
    _queue = answer.then((_) {}, onError: (_) {});
    return answer;
  }

  Future<void> _send(
    Map<String, Object?> request, {
    required bool isOnline,
  }) async {
    _timer?.cancel();
    if (_process == null) await _open(isOnline: isOnline);
    final answers = _answers!;
    try {
      _process!.stdin.writeln(jsonEncode(request));
      await _process!.stdin.flush();
      if (!await answers.moveNext()) {
        final reason = _errors.trim().split('\n').last;
        _close();
        throw ProgramException('The voice stopped: $reason');
      }
    } on IOException catch (error) {
      _close();
      throw ProgramException('The voice stopped: $error');
    }
    _timer = Timer(_idle, _close);
    if (jsonDecode(answers.current) case {
      'ok': false,
      'error': final String error,
    }) {
      throw ProgramException(error);
    }
  }

  Future<void> _open({required bool isOnline}) async {
    final script = File(p.join(await _folder, 'reji_voice.py'));
    await script.parent.create(recursive: true);
    await script.writeAsString(await rootBundle.loadString(_script));
    final process = _process = await _programs.start(
      'uv',
      [..._command, script.path, await _model],
      keepInput: true,
      variables: {
        'HF_HUB_DISABLE_TELEMETRY': '1',
        'PYTHONUNBUFFERED': '1',
        if (!isOnline) 'HF_HUB_OFFLINE': '1',
      },
    );
    _errors = '';
    process.stderr.transform(const Utf8Decoder(allowMalformed: true)).listen((
      text,
    ) {
      _errors = '$_errors$text';
      if (_errors.length > 4000) {
        _errors = _errors.substring(_errors.length - 4000);
      }
    });
    _answers = StreamIterator(
      process.stdout.transform(utf8.decoder).transform(const LineSplitter()),
    );
  }

  void _close() {
    _timer?.cancel();
    _process?.kill();
    _process = null;
    _answers = null;
  }

  @override
  void stop() => _close();
}

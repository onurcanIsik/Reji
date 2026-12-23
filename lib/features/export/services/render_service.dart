import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/models/timeline.dart';
import '../../../core/models/video_plan.dart';
import '../../../core/scene/scene.dart';
import '../../../core/scene/scene_painters.dart';
import '../../../core/services/i_program_service.dart';
import '../../../core/services/program_service.dart';
import '../../production/services/i_music_service.dart';
import 'i_render_service.dart';

part 'video_render.dart';

final renderServiceProvider = Provider<IRenderService>((ref) {
  final service = RenderService(ref.watch(programServiceProvider));
  ref.onDispose(service.stopAll);
  return service;
});

class RenderService implements IRenderService {
  RenderService(this._programs);

  final IProgramService _programs;
  final _processes = <Process>{};

  @override
  void stopAll() {
    for (final process in {..._processes}) {
      process.kill();
    }
  }

  @override
  Stream<double> render(RenderJob job) {
    final progress = StreamController<double>();
    _VideoRender? render;

    Future<void> work() async {
      // Unfinished videos never get the final name.
      final part = p.join(
        p.dirname(job.output),
        '.${p.basenameWithoutExtension(job.output)}.part.mp4',
      );
      final started = render = _VideoRender(
        job,
        part,
        start: (arguments, {keepInput = false}) async {
          final process = await _programs.start(
            'ffmpeg',
            arguments,
            keepInput: keepInput,
          );
          _processes.add(process);
          unawaited(process.exitCode.then((_) => _processes.remove(process)));
          return process;
        },
        onProgress: progress.add,
      );
      try {
        if (!await started.run()) return;
        await File(part).rename(job.output);
        progress.add(1);
      } finally {
        if (File(part).existsSync()) await File(part).delete();
      }
    }

    progress
      ..onListen = () async {
        try {
          await work();
        } on ProgramException catch (error) {
          progress.addError(error);
        } on IOException catch (error) {
          progress.addError(ProgramException('$error'));
        } finally {
          await progress.close();
        }
      }
      ..onCancel = () => render?.cancel();
    return progress.stream;
  }

  @override
  Future<void> makeSheet(String video, String output) async {
    final seconds = (await measure(video))!.inMilliseconds / 1000;
    await Directory(p.dirname(output)).create(recursive: true);
    await _programs.run('ffmpeg', [
      ...['-v', 'error', '-y', '-i', video],
      '-vf',
      'fps=1,scale=216:-2,tile=6x${(seconds / 6).ceil().clamp(1, 30)}',
      ...['-frames:v', '1', output],
    ]);
  }

  @override
  Future<void> grabFrame(String video, double second, String output) =>
      _programs.run('ffmpeg', [
        ...['-v', 'error', '-y', '-ss', '$second', '-i', video],
        ...['-frames:v', '1', output],
      ]);

  @override
  Future<void> saveOpaque(
    Uint8List pixels,
    int width,
    int height,
    String output,
  ) async {
    final process = await _programs.start('ffmpeg', [
      ...['-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgba'],
      ...['-s', '${width}x$height', '-i', 'pipe:0'],
      ...['-vf', 'format=rgb24', '-pred', 'mixed', '-frames:v', '1', output],
    ], keepInput: true);
    final errors = process.stderr
        .transform(const Utf8Decoder(allowMalformed: true))
        .join();
    try {
      process.stdin.add(pixels);
      await process.stdin.close();
    } on IOException {
      // The exit code tells the reason.
    }
    if (await process.exitCode != 0) {
      throw ProgramException('ffmpeg failed: ${(await errors).trim()}');
    }
  }

  @override
  Future<Duration?> measure(String path) async {
    final output = await _programs.run('ffprobe', [
      ...['-v', 'error', '-show_entries', 'format=duration'],
      ...['-of', 'csv=p=0', path],
    ]);
    final seconds = double.tryParse(output);
    return seconds == null
        ? null
        : Duration(milliseconds: (seconds * 1000).round());
  }
}

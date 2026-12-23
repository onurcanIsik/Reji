import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:reji/core/models/timeline.dart';
import 'package:reji/core/services/i_program_service.dart';
import 'package:reji/core/services/program_service.dart';
import 'package:reji/features/export/services/i_render_service.dart';
import 'package:reji/features/export/services/render_service.dart';
import 'package:reji/features/production/services/i_music_service.dart';
import 'package:reji/features/production/services/music_service.dart';

/// Needs FFmpeg on the computer.
void main() {
  final programs = ProgramService();
  final render = RenderService(programs);
  late Directory folder;

  setUp(() => folder = Directory.systemTemp.createTempSync('reji_test'));
  tearDown(() => folder.deleteSync(recursive: true));

  Future<List<int>> pixel(String file, double second, int x, int y) async {
    final output = '${folder.path}/pixel.rgb';
    await programs.run('ffmpeg', [
      ...['-v', 'error', '-y', '-ss', '$second', '-i', file],
      ...['-vf', 'format=rgb24,crop=2:2:$x:$y', '-frames:v', '1'],
      ...['-f', 'rawvideo', output],
    ]);
    return File(output).readAsBytesSync().take(3).toList();
  }

  testWidgets('renders what the timeline says', (tester) async {
    await tester.runAsync(() async {
      if (await programs.find('ffmpeg') == null) {
        return markTestSkipped('FFmpeg is not installed.');
      }
      final media = <MediaItem>[];
      for (final color in ['red', 'blue']) {
        final path = '${folder.path}/$color.mp4';
        await programs.run('ffmpeg', [
          ...['-v', 'error', '-f', 'lavfi', '-i'],
          'color=$color:s=300x650:r=30:d=2',
          ...['-pix_fmt', 'yuv420p', path],
        ]);
        media.add(
          MediaItem(name: color, kind: MediaKind.recording, path: path),
        );
      }
      final song = '${folder.path}/song.wav';
      await const MusicService().compose(MusicMood.calm, song);
      media.add(MediaItem(name: 'song', kind: MediaKind.audio, path: song));

      TimelineClip video(String name, double start, double end, [int? color]) =>
          TimelineClip(
            id: name,
            track: TimelineTrack.video,
            label: name,
            start: start,
            end: end,
            background: color,
          );
      final output = '${folder.path}/video.mp4';
      final progress = await render
          .render(
            RenderJob(
              clips: [
                video('red', 0, 1.5, 0xFF00FF00),
                // Longer than the recording, so its last picture stays.
                video('blue', 1.5, 4),
                const TimelineClip(
                  id: 't',
                  track: TimelineTrack.transition,
                  label: 'fade',
                  start: 1.25,
                  end: 1.75,
                ),
                const TimelineClip(
                  id: 'm',
                  track: TimelineTrack.music,
                  label: 'song',
                  start: 0,
                  end: 4,
                  volume: 0.3,
                ),
              ],
              media: media,
              width: 270,
              fps: 30,
              output: output,
              isDraft: true,
            ),
          )
          .toList();
      expect(progress.last, 1);
      expect((await render.measure(output))!.inMilliseconds, closeTo(4000, 60));

      final [r1, g1, b1] = await pixel(output, 0.5, 4, 4);
      // The background has a soft light in its corner.
      expect(g1, greaterThan(200));
      expect(g1, greaterThan(max(r1, b1) + 100));
      expect((await pixel(output, 0.5, 134, 300)).first, greaterThan(230));
      expect((await pixel(output, 3.8, 4, 4)).last, greaterThan(230));
      final mixed = await pixel(output, 1.5, 134, 300);
      expect(mixed.first, inInclusiveRange(60, 200));
      expect(mixed.last, inInclusiveRange(60, 200));
      expect(
        folder.listSync().where((file) => file.path.contains('.part')),
        isEmpty,
      );

      final shot = '${folder.path}/shot.png';
      await render.saveOpaque(Uint8List(4 * 20 * 10), 20, 10, shot);
      await render.grabFrame(media.first.path!, 1, '${folder.path}/frame.png');
      expect(File('${folder.path}/frame.png').existsSync(), isTrue);
      expect(File(shot).readAsBytesSync()[25], 2, reason: 'no transparency');
    });
  });

  testWidgets('explains why a render failed', (tester) async {
    await tester.runAsync(() async {
      if (await programs.find('ffmpeg') == null) {
        return markTestSkipped('FFmpeg is not installed.');
      }
      final broken = File('${folder.path}/broken.mp4')..writeAsStringSync('x');
      await expectLater(
        render
            .render(
              RenderJob(
                clips: const [
                  TimelineClip(
                    id: 'v',
                    track: TimelineTrack.video,
                    label: 'v',
                    start: 0,
                    end: 1,
                  ),
                ],
                media: [
                  MediaItem(
                    name: 'v',
                    kind: MediaKind.recording,
                    path: broken.path,
                  ),
                ],
                width: 270,
                fps: 30,
                output: '${folder.path}/out.mp4',
              ),
            )
            .drain<void>(),
        throwsA(isA<ProgramException>()),
      );
      expect(File('${folder.path}/out.mp4').existsSync(), isFalse);
    });
  });
}

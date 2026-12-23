import 'package:flutter_test/flutter_test.dart';
import 'package:reji/core/models/timeline.dart';
import 'package:reji/core/models/timeline_edits.dart';
import 'package:reji/core/models/video_brief.dart';

TimelineClip clip(
  String id,
  TimelineTrack track,
  double start,
  double end, {
  double mediaStart = 0,
  VideoLanguage? language,
}) => TimelineClip(
  id: id,
  track: track,
  label: id,
  start: start,
  end: end,
  mediaStart: mediaStart,
  language: language,
);

void main() {
  final a = clip('a', TimelineTrack.video, 0, 4, mediaStart: 1);
  final b = clip('b', TimelineTrack.video, 4, 6);
  final c = clip('c', TimelineTrack.video, 6, 9);
  final textA = clip('ta', TimelineTrack.text, 0.5, 3.8);
  final textB = clip('tb', TimelineTrack.text, 4.2, 5.8);
  final cut = clip('x', TimelineTrack.transition, 3.7, 4.3);
  final music = clip('m', TimelineTrack.music, 0, 9);
  final clips = [a, b, c, textA, textB, cut, music];

  (double, double) at(List<TimelineClip> clips, String id) {
    final found = clips.firstWhere((clip) => clip.id == id);
    double round(double value) => (value * 1000).round() / 1000;
    return (round(found.start), round(found.end));
  }

  test('shortening a video pulls the rest along', () {
    final result = TimelineEdits.trim(clips, a, end: 3, mediaSeconds: 5);
    expect(at(result, 'a'), (0, 3));
    expect(at(result, 'b'), (3, 5));
    expect(at(result, 'c'), (5, 8));
    expect(at(result, 'ta'), (0.5, 3));
    expect(at(result, 'tb'), (3.2, 4.8));
    expect(at(result, 'x'), (2.7, 3.3));
    expect(at(result, 'm'), (0, 9));
  });

  test('a video cannot be longer than its recording', () {
    final result = TimelineEdits.trim(clips, a, end: 20, mediaSeconds: 6);
    expect(at(result, 'a'), (0, 5));
    expect(at(result, 'b'), (5, 7));
  });

  test('trimming the start skips a part of the recording', () {
    final result = TimelineEdits.trim(clips, a, start: 1, mediaSeconds: 6);
    expect(at(result, 'a'), (0, 3));
    expect(result.first.mediaStart, 2);
    final back = TimelineEdits.trim(clips, a, start: -5, mediaSeconds: 6);
    expect(back.first.mediaStart, 0);
    expect(at(back, 'a'), (0, 5));
  });

  test('texts stop at their neighbours', () {
    expect(at(TimelineEdits.move(clips, textA, 9), 'ta').$2, 4.2);
    expect(at(TimelineEdits.move(clips, textA, -9), 'ta').$1, 0);
    expect(at(TimelineEdits.trim(clips, textA, end: 5), 'ta').$2, 4.2);
    expect(at(TimelineEdits.trim(clips, textB, start: 5.79), 'tb').$1, 5.5);
  });

  test('a moved video takes its texts along', () {
    final index = TimelineEdits.indexAt(clips, c, 0.5, VideoLanguage.tr);
    expect(index, 0);
    final result = TimelineEdits.reorder(clips, c, index, VideoLanguage.tr);
    expect(at(result, 'c'), (0, 3));
    expect(at(result, 'a'), (3, 7));
    expect(at(result, 'b'), (7, 9));
    expect(at(result, 'ta'), (3.5, 6.8));
    expect(at(result, 'tb'), (7.2, 8.8));
    expect(at(result, 'x'), (2.7, 3.3), reason: 'stays on the first cut');
  });

  test('closes gaps', () {
    final holey = [
      for (final clip in clips)
        if (clip.id != 'b' && clip.id != 'x') clip,
    ];
    expect(TimelineEdits.gaps(holey, VideoLanguage.tr), [(start: 4, end: 6)]);
    final result = TimelineEdits.closeGaps(holey, VideoLanguage.tr);
    expect(at(result, 'c'), (4, 7));
    expect(result.any((clip) => clip.id == 'tb'), isFalse);
    expect(TimelineEdits.gaps(result, VideoLanguage.tr), isEmpty);
  });

  test('finds cuts without a transition', () {
    expect(TimelineEdits.freeCuts(clips, VideoLanguage.tr), [6]);
  });

  test('another language stays where it is', () {
    final trVideo = clip(
      'v',
      TimelineTrack.video,
      0,
      4,
      language: VideoLanguage.tr,
    );
    final enText = clip(
      'e',
      TimelineTrack.text,
      5,
      6,
      language: VideoLanguage.en,
    );
    final result = TimelineEdits.trim([trVideo, enText], trVideo, end: 2);
    expect(at(result, 'e'), (5, 6));
  });
}

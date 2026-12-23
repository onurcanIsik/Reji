import 'package:flutter_test/flutter_test.dart';
import 'package:reji/core/models/timeline.dart';
import 'package:reji/core/models/video_plan.dart';

TimelineClip _clip(
  TimelineTrack track,
  String label,
  double start,
  double end,
) => TimelineClip(
  id: '$label$start',
  track: track,
  label: label,
  start: start,
  end: end,
);

void main() {
  test('fills gaps and ignores longer music', () {
    final plan = VideoPlan([
      _clip(TimelineTrack.video, 'a', 1, 3),
      _clip(TimelineTrack.text, 'x', 0, 4),
      _clip(TimelineTrack.music, 'm', 0, 30),
    ]);
    expect(plan.duration, 4);
    expect(plan.segments.map((s) => (s.clip?.label, s.start, s.end)), [
      (null, 0, 1),
      ('a', 1, 3),
      (null, 3, 4),
    ]);
  });

  test('puts both pictures on the screen during a transition', () {
    final plan = VideoPlan([
      _clip(TimelineTrack.video, 'a', 0, 3),
      _clip(TimelineTrack.video, 'b', 3, 6),
      _clip(TimelineTrack.text, 'x', 0, 3),
      _clip(TimelineTrack.text, 'y', 3, 6),
      _clip(TimelineTrack.transition, 'slide', 2.75, 3.25),
    ]);
    expect(plan.frameAt(2)!.next, isNull);
    for (final (position, progress) in [(2.8, 0.1), (3.0, 0.5), (3.2, 0.9)]) {
      final frame = plan.frameAt(position)!;
      expect(frame.current.clip!.label, 'a');
      expect(frame.next!.clip!.label, 'b');
      expect(frame.next!.transition, TransitionKind.slide);
      expect(frame.progress, closeTo(progress, 0.001));
      expect(plan.textAt(frame.current, position)!.label, 'x');
      expect(plan.textAt(frame.next!, position)!.label, 'y');
    }
    expect(plan.frameAt(3.3)!.current.clip!.label, 'b');
    expect(plan.frameAt(6)!.current.clip!.label, 'b');
  });

  test('ignores a transition that lost its cut', () {
    final plan = VideoPlan([
      _clip(TimelineTrack.video, 'a', 0, 6),
      _clip(TimelineTrack.transition, 'fade', 2.75, 3.25),
    ]);
    expect(plan.frameAt(3)!.next, isNull);
  });
}

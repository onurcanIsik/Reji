import 'dart:typed_data';

import '../../../core/models/timeline.dart';

class RenderJob {
  const RenderJob({
    required this.clips,
    required this.media,
    required this.width,
    required this.fps,
    required this.output,
    this.sounds = const {},
    this.isDraft = false,
  });

  /// Clips of one language.
  final List<TimelineClip> clips;
  final List<MediaItem> media;

  /// The height is 16/9 of it.
  final int width;
  final int fps;
  final String output;

  /// Sound files for the transitions.
  final Map<TransitionKind, String> sounds;

  /// Faster, with lower quality.
  final bool isDraft;
}

/// Makes files with FFmpeg. Failures are a `ProgramException`.
abstract interface class IRenderService {
  /// Reports the progress from 0 to 1. Cancelling stops the render.
  Stream<double> render(RenderJob job);

  /// Writes one picture per second of the video into an image.
  Future<void> makeSheet(String video, String output);

  /// Saves one picture of a recording.
  Future<void> grabFrame(String video, double second, String output);

  /// Writes RGBA pixels as a PNG without transparency, which App Store refuses.
  Future<void> saveOpaque(
    Uint8List pixels,
    int width,
    int height,
    String output,
  );

  /// Null for pictures.
  Future<Duration?> measure(String path);

  void stopAll();
}

import '../../../core/models/timeline.dart';

/// The message is for Claude, so that it can fix the demo.
class RecorderException implements Exception {
  const RecorderException(this.message);

  final String message;
}

class Recording {
  const Recording(this.clip, this.sheet);

  final MediaItem clip;

  /// One picture per second, inside the working copy.
  final String sheet;
}

/// Works on a copy of the user's app and records it in a simulator.
abstract interface class IRecorderService {
  /// Creates or refreshes the copy and returns its folder.
  Future<String> prepare(int projectId, String source);

  Future<void> build(int projectId);

  Future<Recording> record(int projectId, String scene, String language);

  void stop(int projectId);

  /// Turns off the simulator.
  Future<void> rest();

  /// Deletes the copy and the clips.
  Future<void> discard(int projectId);
}

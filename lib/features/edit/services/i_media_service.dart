import '../../../core/models/timeline.dart';

/// Files that the user brings.
abstract interface class IMediaService {
  Future<List<String>> pick();

  /// Copies the file into the project, so that it stays when the original is
  /// moved. Null when it is not a video, picture or sound.
  Future<MediaItem?> keep(int projectId, String path, Set<String> takenNames);

  /// The path of a small picture. Null for sounds and missing files.
  Future<String?> thumbnail(MediaItem item);
}

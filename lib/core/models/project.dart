import 'package:equatable/equatable.dart';

import 'timeline.dart';
import 'video_brief.dart';

enum ProjectStatus { draft, recording, ready }

class Project extends Equatable {
  const Project({
    required this.id,
    required this.title,
    required this.app,
    required this.language,
    this.output = VideoOutput.reel,
    required this.status,
    this.iconPath,
    this.cover,
    this.duration = Duration.zero,
    this.frameCount,
  });

  final int id;
  final String title;
  final String app;
  final VideoLanguage language;
  final VideoOutput output;
  final ProjectStatus status;
  final String? iconPath;

  /// The first recording or picture of the project.
  final MediaItem? cover;
  final Duration duration;

  /// Set for still image sets, which have no duration.
  final int? frameCount;

  /// Has no video.
  bool get isOnlyShots => output == VideoOutput.storeShots;

  @override
  List<Object?> get props => [
    id,
    title,
    app,
    language,
    output,
    status,
    iconPath,
    cover,
    duration,
    frameCount,
  ];
}

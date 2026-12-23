import 'package:equatable/equatable.dart';

import '../constants/app_strings.dart';
import '../constants/model_strings.dart';
import '../utils/time_format.dart';
import 'timeline.dart';
import 'video_brief.dart';

enum ProjectStatus {
  draft(ModelStrings.draft),
  recording(ModelStrings.recording),
  ready(AppStrings.ready);

  const ProjectStatus(this.label);

  final String label;
}

class Project extends Equatable {
  const Project({
    required this.id,
    required this.title,
    required this.app,
    required this.format,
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
  final String format;
  final VideoOutput output;
  final ProjectStatus status;
  final String? iconPath;

  /// The first recording or picture of the project.
  final MediaItem? cover;
  final Duration duration;

  /// Set for still image sets, which have no duration.
  final int? frameCount;

  /// Null until something is recorded.
  String? get lengthLabel {
    if (frameCount case final count?) return ModelStrings.frameCount(count);
    return duration == Duration.zero ? null : shortTime(duration);
  }

  @override
  List<Object?> get props => [
    id,
    title,
    app,
    format,
    output,
    status,
    iconPath,
    cover,
    duration,
    frameCount,
  ];
}

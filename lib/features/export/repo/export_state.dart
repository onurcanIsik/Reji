import 'package:equatable/equatable.dart';

import '../../../core/constants/export_strings.dart';
import '../../../core/models/video_brief.dart';

enum ExportResolution {
  hd(ExportStrings.hd, 720),
  fullHd(ExportStrings.fullHd, 1080),
  uhd(ExportStrings.uhd, 2160);

  const ExportResolution(this.label, this.width);

  final String label;
  final int width;
}

class ExportFile extends Equatable {
  const ExportFile(this.name, {this.progress, this.path});

  final String name;

  /// Null until its turn comes.
  final double? progress;

  /// Null until it is finished.
  final String? path;

  @override
  List<Object?> get props => [name, progress, path];
}

class ExportState extends Equatable {
  const ExportState({
    required this.fileName,
    this.resolution = ExportResolution.fullHd,
    this.fps = 30,
    this.language = VideoLanguage.tr,
    this.isBilingual = false,
    this.videoLanguages = const {},
    this.shotCount = 0,
    this.hasDraftVoice = false,
    this.files = const [],
    this.isRunning = false,
    this.error,
  });

  final String fileName;
  final ExportResolution resolution;
  final int fps;
  final VideoLanguage language;
  final bool isBilingual;

  /// Languages that have something to show.
  final Set<VideoLanguage> videoLanguages;
  final int shotCount;

  /// Whether a voice is used that may not be published.
  final bool hasDraftVoice;

  /// What was exported, or is being exported.
  final List<ExportFile> files;
  final bool isRunning;
  final String? error;

  bool get isDone =>
      files.isNotEmpty && files.every((file) => file.path != null);

  bool get isEmpty => videoLanguages.isEmpty && shotCount == 0;

  List<VideoLanguage> get languages => [
    for (final l in const [VideoLanguage.tr, VideoLanguage.en])
      if (videoLanguages.contains(l) &&
          (language == VideoLanguage.both || language == l))
        l,
  ];

  ExportState copyWith({
    String? fileName,
    ExportResolution? resolution,
    int? fps,
    VideoLanguage? language,
    bool? isBilingual,
    Set<VideoLanguage>? videoLanguages,
    int? shotCount,
    bool? hasDraftVoice,
    List<ExportFile>? files,
    bool? isRunning,
    String? Function()? error,
  }) => ExportState(
    fileName: fileName ?? this.fileName,
    resolution: resolution ?? this.resolution,
    fps: fps ?? this.fps,
    language: language ?? this.language,
    isBilingual: isBilingual ?? this.isBilingual,
    videoLanguages: videoLanguages ?? this.videoLanguages,
    shotCount: shotCount ?? this.shotCount,
    hasDraftVoice: hasDraftVoice ?? this.hasDraftVoice,
    files: files ?? this.files,
    isRunning: isRunning ?? this.isRunning,
    error: error != null ? error() : this.error,
  );

  @override
  List<Object?> get props => [
    fileName,
    resolution,
    fps,
    language,
    isBilingual,
    videoLanguages,
    shotCount,
    hasDraftVoice,
    files,
    isRunning,
    error,
  ];
}

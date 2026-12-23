import 'package:equatable/equatable.dart';

import '../../../core/models/shot.dart';
import '../../../core/models/timeline.dart';
import '../../../core/models/video_brief.dart';

class ShotsState extends Equatable {
  const ShotsState({
    this.all = const [],
    this.media = const [],
    this.fonts = const [],
    this.font = 'Inter',
    this.sizes = const [ShotSize.appStore],
    this.size = ShotSize.appStore,
    this.language = VideoLanguage.tr,
    this.isBilingual = false,
    this.isLoaded = false,
    this.shotId,
    this.layerId,
    this.history = const [],
    this.isExporting = false,
    this.error,
  });

  /// Images of every language, in order.
  final List<Shot> all;
  final List<MediaItem> media;

  /// Families that the user added.
  final List<String> fonts;

  /// For the first headline.
  final String font;
  final List<ShotSize> sizes;

  /// The store that the canvas shows.
  final ShotSize size;
  final VideoLanguage language;
  final bool isBilingual;
  final bool isLoaded;
  final String? shotId;
  final String? layerId;
  final List<List<Shot>> history;
  final bool isExporting;
  final String? error;

  List<Shot> get shots => [
    for (final shot in all)
      if (shot.language == language) shot,
  ];

  Shot? get shot =>
      shots.where((shot) => shot.id == shotId).firstOrNull ?? shots.firstOrNull;

  ShotLayer? get layer =>
      shot?.layers.where((layer) => layer.id == layerId).firstOrNull;

  ShotsState copyWith({
    List<Shot>? all,
    List<MediaItem>? media,
    List<String>? fonts,
    String? font,
    List<ShotSize>? sizes,
    ShotSize? size,
    VideoLanguage? language,
    bool? isBilingual,
    bool? isLoaded,
    String? Function()? shotId,
    String? Function()? layerId,
    List<List<Shot>>? history,
    bool? isExporting,
    String? Function()? error,
  }) => ShotsState(
    all: all ?? this.all,
    media: media ?? this.media,
    fonts: fonts ?? this.fonts,
    font: font ?? this.font,
    sizes: sizes ?? this.sizes,
    size: size ?? this.size,
    language: language ?? this.language,
    isBilingual: isBilingual ?? this.isBilingual,
    isLoaded: isLoaded ?? this.isLoaded,
    shotId: shotId != null ? shotId() : this.shotId,
    layerId: layerId != null ? layerId() : this.layerId,
    history: history ?? this.history,
    isExporting: isExporting ?? this.isExporting,
    error: error != null ? error() : this.error,
  );

  @override
  List<Object?> get props => [
    all,
    media,
    fonts,
    font,
    sizes,
    size,
    language,
    isBilingual,
    isLoaded,
    shotId,
    layerId,
    history,
    isExporting,
    error,
  ];
}

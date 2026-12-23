import 'package:reji_core/reji_core.dart';

import '../models/project.dart';
import '../models/shot.dart';
import '../models/shot_layouts.dart';
import '../models/timeline.dart';
import '../models/video_brief.dart';
import '../utils/time_format.dart';
import 'l10n.dart';

/// Names of the models in the interface.

extension VideoOutputLabel on VideoOutput {
  String label(AppLocalizations l10n) => switch (this) {
    VideoOutput.reel => l10n.modelReel,
    VideoOutput.storeShots => l10n.modelStoreShots,
    VideoOutput.both => l10n.modelReelAndShots,
  };
}

extension NarrationLabel on Narration {
  String label(AppLocalizations l10n) => switch (this) {
    Narration.voice => l10n.modelVoice,
    Narration.textOnly => l10n.modelTextOnly,
  };
}

extension AppProjectLabel on AppProject {
  String summary(AppLocalizations l10n) => switch (platforms) {
    [] => l10n.modelFlutterProject,
    [final only] => l10n.modelFlutterProjectOn(only),
    [...final head, final last] => l10n.modelFlutterProjectOn(
      l10n.listEnd(head.join(', '), last),
    ),
  };
}

extension ProjectStatusLabel on ProjectStatus {
  String label(AppLocalizations l10n) => switch (this) {
    ProjectStatus.draft => l10n.modelDraft,
    ProjectStatus.recording => l10n.modelRecording,
    ProjectStatus.ready => l10n.ready,
  };
}

extension ProjectLabel on Project {
  String format(AppLocalizations l10n) =>
      '${output.label(l10n)}, ${language.label}';

  /// Null until something is recorded.
  String? length(AppLocalizations l10n) => switch (frameCount) {
    final count? => l10n.modelFrameCount(count),
    null when duration == Duration.zero => null,
    null => shortTime(duration),
  };
}

extension ProductionStageLabel on ProductionStage {
  String label(AppLocalizations l10n) => switch (this) {
    ProductionStage.inspect => l10n.productionInspect,
    ProductionStage.script => l10n.productionScript,
    ProductionStage.record => l10n.productionRecord,
    ProductionStage.voice => l10n.productionVoice,
    ProductionStage.edit => l10n.productionEdit,
    ProductionStage.review => l10n.productionReview,
  };
}

extension TimelineTrackLabel on TimelineTrack {
  String label(AppLocalizations l10n) => switch (this) {
    TimelineTrack.video => l10n.modelTrackVideo,
    TimelineTrack.text => l10n.modelTrackText,
    TimelineTrack.transition => l10n.modelTrackTransition,
    TimelineTrack.narration => l10n.narration,
    TimelineTrack.music => l10n.modelTrackMusic,
  };
}

extension TimelineClipLabel on TimelineClip {
  /// What the timeline shows.
  String title(AppLocalizations l10n) => switch (track) {
    TimelineTrack.transition =>
      TransitionKind.values.asNameMap()[label]?.label(l10n) ?? label,
    TimelineTrack.music => '$label, ${l10n.percent((volume * 100).round())}',
    TimelineTrack.text => label.replaceAll('*', ''),
    _ => label,
  };
}

extension TransitionKindLabel on TransitionKind {
  String label(AppLocalizations l10n) => switch (this) {
    TransitionKind.fade => l10n.modelFade,
    TransitionKind.slide => l10n.modelSlide,
    TransitionKind.push => l10n.modelPush,
    TransitionKind.zoom => l10n.modelZoomThrough,
    TransitionKind.flip => l10n.modelFlip,
    TransitionKind.circle => l10n.modelCircle,
  };
}

extension PictureEffectLabel on PictureEffect {
  String label(AppLocalizations l10n) => switch (this) {
    PictureEffect.zoom => l10n.modelSlowZoom,
    PictureEffect.tilt => l10n.modelTilt,
    PictureEffect.float => l10n.modelFloat,
    PictureEffect.rise => l10n.modelRiseIn,
    PictureEffect.still => l10n.modelStill,
  };
}

extension TextEffectLabel on TextEffect {
  String label(AppLocalizations l10n) => switch (this) {
    TextEffect.rise => l10n.modelWordByWord,
    TextEffect.pop => l10n.modelPop,
    TextEffect.type => l10n.modelTypewriter,
    TextEffect.still => l10n.modelStill,
  };
}

extension MediaKindLabel on MediaKind {
  String label(AppLocalizations l10n) => switch (this) {
    MediaKind.recording => l10n.modelRecordedByClaude,
    MediaKind.image => l10n.modelImage,
    MediaKind.audio => l10n.modelAudio,
    MediaKind.speech => l10n.modelSpeech,
    MediaKind.voice => l10n.modelDraftVoice,
  };
}

extension MediaItemLabel on MediaItem {
  String summary(AppLocalizations l10n) => switch (length) {
    final length? => '${kind.label(l10n)}, ${shortTime(length)}',
    null => kind.label(l10n),
  };
}

extension LayerKindLabel on LayerKind {
  String label(AppLocalizations l10n) => switch (this) {
    LayerKind.text => l10n.shotsText,
    LayerKind.phone => l10n.shotsPhone,
    LayerKind.image => l10n.shotsImage,
  };
}

extension ShotLayerLabel on ShotLayer {
  String title(AppLocalizations l10n) =>
      kind == LayerKind.text && text.trim().isNotEmpty
      ? text.replaceAll('\n', ' ')
      : kind.label(l10n);
}

extension ShotLayoutLabel on ShotLayout {
  String label(AppLocalizations l10n) => switch (this) {
    ShotLayout.textTop => l10n.shotsLayoutTop,
    ShotLayout.textBottom => l10n.shotsLayoutBottom,
    ShotLayout.tilted => l10n.shotsLayoutTilted,
    ShotLayout.close => l10n.shotsLayoutClose,
    ShotLayout.duo => l10n.shotsLayoutDuo,
  };
}

import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/labels.dart';
import '../../../core/models/timeline.dart';
import '../../../core/theme/reji_theme.dart';
import 'timeline_painters.dart';
import 'track_color.dart';

class TimelineClipView extends StatelessWidget {
  const TimelineClipView({
    super.key,
    required this.clip,
    required this.selected,
    this.isHeld = false,
    this.onTap,
  });

  final TimelineClip clip;
  final bool selected;

  /// Whether Claude is working on the clip.
  final bool isHeld;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;
    final radius = BorderRadius.circular(3);

    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          alignment: Alignment.centerLeft,
          clipBehavior: Clip.antiAlias,
          padding: const EdgeInsets.symmetric(horizontal: RejiSpace.sm),
          decoration: BoxDecoration(
            color: clip.track.color(c),
            borderRadius: radius,
          ),
          foregroundDecoration: selected || isHeld
              ? BoxDecoration(
                  border: Border.all(
                    color: isHeld ? c.accent : c.onClip,
                    width: 2,
                  ),
                  borderRadius: radius,
                )
              : null,
          child: Row(
            spacing: RejiSpace.lg,
            children: [
              Flexible(
                child: Text(
                  clip.title(context.l10n),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.fade,
                  style: RejiText.caption.copyWith(
                    color: c.onClip,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (clip.track == TimelineTrack.music)
                Expanded(
                  flex: 9,
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: WaveformPainter(c.waveform),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

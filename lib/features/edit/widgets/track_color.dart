import 'package:flutter/material.dart';

import '../../../core/models/timeline.dart';
import '../../../core/theme/reji_theme.dart';

extension TrackColor on TimelineTrack {
  Color color(RejiColors c) => switch (this) {
    TimelineTrack.video => c.clipVideo,
    TimelineTrack.text => c.clipText,
    TimelineTrack.transition => c.clipTransition,
    TimelineTrack.narration => c.clipNarration,
    TimelineTrack.music => c.clipMusic,
  };
}

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../core/models/project.dart';
import '../../../core/models/timeline.dart';
import '../../../core/theme/reji_theme.dart';
import '../../../core/widgets/app_icon_view.dart';
import '../../../core/widgets/reji_segments.dart';
import 'clip_player.dart';

/// Plays the last clip, or the one that the user picks.
class PhonePreview extends HookWidget {
  const PhonePreview(this.project, {super.key, required this.clips});

  final Project project;
  final List<MediaItem> clips;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;
    final picked = useState<String?>(null);
    final clip =
        clips.where((clip) => clip.name == picked.value).firstOrNull ??
        clips.lastOrNull;
    useEffect(() {
      picked.value = null;
      return null;
    }, [clips.length]);

    final phone = Container(
      width: 292,
      height: 600,
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: const Color(0xFF050607),
        border: Border.all(color: c.lineField),
        borderRadius: BorderRadius.circular(46),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(36),
        child: ColoredBox(
          color: c.window,
          child: clip?.path == null ? _app() : ClipPlayer(clip!.path!),
        ),
      ),
    );

    if (clips.length < 2) return phone;
    return Column(
      spacing: RejiSpace.md,
      children: [
        phone,
        SizedBox(
          width: 520,
          child: Center(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: RejiSegments<String>(
                options: {
                  for (final clip in clips)
                    clip.name: clip.name.replaceFirst('.mp4', ''),
                },
                selected: clip!.name,
                onSelected: (name) => picked.value = name,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _app() => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: RejiSpace.lg,
      children: [
        AppIconView(name: project.app, size: 84, iconPath: project.iconPath),
        Text(
          project.app,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: RejiText.heading,
        ),
      ],
    ),
  );
}

import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/labels.dart';
import '../../../core/theme/reji_theme.dart';
import '../../../core/widgets/app_icon_view.dart';
import '../../../core/widgets/settings_group.dart';
import '../repo/new_video_state.dart';

class ProjectSummary extends StatelessWidget {
  const ProjectSummary(this.state, {super.key});

  final NewVideoState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.reji;
    final app = state.app;
    final muted = RejiText.caption.copyWith(color: c.textMuted);

    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: RejiSpace.md),
      decoration: BoxDecoration(
        color: c.window,
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(RejiRadius.control),
      ),
      child: app == null
          ? Align(
              alignment: Alignment.centerLeft,
              child: Text(
                state.failure?.message ?? l10n.newVideoPickFolderHint,
                style: RejiText.body.copyWith(
                  color: state.failure == null ? c.textMuted : c.recording,
                ),
              ),
            )
          : Row(
              children: [
                AppIconView(name: app.name, size: 34, iconPath: app.iconPath),
                const SizedBox(width: RejiSpace.md),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app.name,
                        style: RejiText.bodyStrong,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        app.summary(l10n),
                        style: muted,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: RejiSpace.sm),
                StatusLabel(l10n.newVideoRecognized),
              ],
            ),
    );
  }
}

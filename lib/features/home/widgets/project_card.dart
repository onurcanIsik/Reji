import 'package:flutter/material.dart';

import '../../../core/widgets/app_icon_view.dart';
import '../../../core/widgets/status_dot.dart';
import '../../../core/models/project.dart';
import '../../../core/theme/reji_theme.dart';
import '../../edit/widgets/media_thumbnail.dart';

class ProjectCard extends StatelessWidget {
  const ProjectCard(this.project, {super.key, required this.onTap});

  static const height = 302.0;

  final Project project;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;
    final muted = RejiText.caption.copyWith(color: c.textMuted);

    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        hoverColor: Colors.transparent,
        borderRadius: BorderRadius.circular(RejiRadius.control),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: c.canvas,
                  border: Border.all(color: c.line),
                  borderRadius: BorderRadius.circular(RejiRadius.control),
                ),
                child: Stack(
                  children: [
                    if (project.cover case final cover?)
                      Positioned.fill(child: MediaThumbnail(cover))
                    else
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(RejiSpace.lg),
                          child: AppIconView(
                            name: project.app,
                            size: 72,
                            iconPath: project.iconPath,
                          ),
                        ),
                      ),
                    if (project.lengthLabel case final length?)
                      Positioned(
                        right: RejiSpace.sm,
                        bottom: RejiSpace.sm,
                        child: _LengthBadge(length),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              project.title,
              style: RejiText.bodyStrong,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Row(
              spacing: 6,
              children: [
                Expanded(
                  child: Text(
                    '${project.app}, ${project.format}',
                    style: muted,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                StatusDot(switch (project.status) {
                  ProjectStatus.draft => c.idle,
                  ProjectStatus.recording => c.working,
                  ProjectStatus.ready => c.accent,
                }),
                Text(project.status.label, style: muted),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LengthBadge extends StatelessWidget {
  const _LengthBadge(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: c.window,
        borderRadius: BorderRadius.circular(RejiRadius.clip),
      ),
      child: Text(label, style: RejiText.monoSmall.copyWith(color: c.text)),
    );
  }
}

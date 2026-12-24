import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/models/project.dart';
import '../../../core/theme/reji_theme.dart';
import '../../../core/widgets/app_icon_view.dart';
import '../repo/shots_provider.dart';
import 'shot_pictures.dart';

/// A project with its first store screenshots.
class ShotProjectCard extends ConsumerWidget {
  const ShotProjectCard(this.project, {super.key, required this.onTap});

  static const height = 270.0;
  static const _shown = 3;

  final Project project;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.reji;
    final state = ref.watch(shotsProvider(project.id));
    final service = ref.watch(shotServiceProvider);
    final shots = state.shots.isEmpty ? state.all : state.shots;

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
                padding: const EdgeInsets.all(RejiSpace.md),
                decoration: BoxDecoration(
                  color: c.canvas,
                  border: Border.all(color: c.line),
                  borderRadius: BorderRadius.circular(RejiRadius.control),
                ),
                child: shots.isEmpty
                    ? Center(
                        child: AppIconView(
                          name: project.app,
                          size: 72,
                          iconPath: project.iconPath,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: RejiSpace.sm,
                        children: [
                          for (final shot in shots.take(_shown))
                            Flexible(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  RejiRadius.clip,
                                ),
                                child: ShotPicture(
                                  key: ValueKey(shot.id),
                                  service: service,
                                  projectId: project.id,
                                  shot: shot,
                                  size: state.size,
                                  media: state.media,
                                ),
                              ),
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
            Text(
              '${project.app}, ${l10n.shotsCount(state.all.length)}',
              style: RejiText.caption.copyWith(color: c.textMuted),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

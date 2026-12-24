import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app/reji_route.dart';
import '../../../core/app/screen_bar.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/models/project.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/theme/reji_theme.dart';
import '../../../core/widgets/delete_menu.dart';
import '../../../core/widgets/failure_snack.dart';
import '../../home/repo/home_provider.dart';
import '../../new_video/view/start_video.dart';
import '../../production/view/production_view.dart';
import '../widgets/shot_project_card.dart';
import 'shots_view.dart';

/// The store screenshots of every project.
class ShotProjectsView extends ConsumerWidget {
  const ShotProjectsView({super.key});

  void _open(BuildContext context, Project project) => Navigator.push(
    context,
    rejiRoute<void>(
      project.isOnlyShots && project.status == ProjectStatus.recording
          ? ProductionView(project: project)
          : ShotsView(project: project),
    ),
  );

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Project project,
  ) async {
    final result = await ref.read(homeProvider.notifier).delete(project.id);
    if (!context.mounted) return;
    result.fold((failure) => showFailure(context, failure), (_) {});
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(homeProvider);
    final message = state.failure?.message ?? l10n.shotsNoProjects;

    return Column(
      children: [
        ScreenBar(
          title: l10n.shotsTitle,
          actions: [
            FilledButton.icon(
              onPressed: () =>
                  startVideo(context, ref, output: VideoOutput.storeShots),
              icon: const Icon(Icons.add, size: RejiSize.icon),
              label: Text(l10n.shotsNew),
            ),
          ],
        ),
        Expanded(
          child: state.isLoading
              ? const Center(child: CircularProgressIndicator())
              : state.failure != null || state.projects.isEmpty
              ? Center(
                  child: Text(
                    message,
                    style: RejiText.body.copyWith(
                      color: context.reji.textMuted,
                    ),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(RejiSpace.xxl),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 360,
                    mainAxisExtent: ShotProjectCard.height,
                    crossAxisSpacing: 18,
                    mainAxisSpacing: RejiSpace.xxl,
                  ),
                  itemCount: state.projects.length,
                  itemBuilder: (context, index) {
                    final project = state.projects[index];
                    final card = ShotProjectCard(
                      project,
                      key: ValueKey(project.id),
                      onTap: () => _open(context, project),
                    );
                    // Deleting a video belongs to the projects screen.
                    if (!project.isOnlyShots) return card;
                    return DeleteMenu(
                      name: project.title,
                      note: l10n.homeDeleteNote,
                      onDelete: () => _delete(context, ref, project),
                      child: card,
                    );
                  },
                ),
        ),
      ],
    );
  }
}

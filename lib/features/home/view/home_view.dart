import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app/reji_route.dart';
import '../../../core/app/screen_bar.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/home_strings.dart';
import '../../../core/models/project.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/theme/reji_theme.dart';
import '../../../core/widgets/delete_menu.dart';
import '../../../core/widgets/failure_snack.dart';
import '../../../core/widgets/reji_segments.dart';
import '../../edit/view/edit_view.dart';
import '../../new_video/view/start_video.dart';
import '../../production/view/production_view.dart';
import '../../shots/view/shots_view.dart';
import '../repo/home_provider.dart';
import '../widgets/project_card.dart';
import '../widgets/search_field.dart';

class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeProvider);
    final notifier = ref.read(homeProvider.notifier);

    return Column(
      children: [
        ScreenBar(
          title: AppStrings.projects,
          filter: state.apps.isEmpty
              ? null
              : RejiSegments<String?>(
                  options: {
                    null: HomeStrings.all,
                    for (final app in state.apps) app: app,
                  },
                  selected: state.selectedApp,
                  onSelected: notifier.selectApp,
                ),
          actions: [
            SearchField(initialValue: state.query, onChanged: notifier.search),
            FilledButton.icon(
              onPressed: () => startVideo(context, ref),
              icon: const Icon(Icons.add, size: RejiSize.icon),
              label: const Text(AppStrings.newVideo),
            ),
          ],
        ),
        Expanded(
          child: state.isLoading
              ? const Center(child: CircularProgressIndicator())
              : state.failure != null
              ? _Message(state.failure!.message)
              : state.projects.isEmpty
              ? const _Message(HomeStrings.empty)
              : _ProjectGrid(
                  state.visibleProjects,
                  onDelete: (project) async {
                    final result = await notifier.delete(project.id);
                    if (!context.mounted) return;
                    result.fold((f) => showFailure(context, f), (_) {});
                  },
                ),
        ),
      ],
    );
  }
}

class _ProjectGrid extends StatelessWidget {
  const _ProjectGrid(this.projects, {required this.onDelete});

  final List<Project> projects;
  final ValueChanged<Project> onDelete;

  @override
  Widget build(BuildContext context) {
    if (projects.isEmpty) return const _Message(HomeStrings.noMatch);

    return GridView.builder(
      padding: const EdgeInsets.all(RejiSpace.xxl),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 224,
        mainAxisExtent: ProjectCard.height,
        crossAxisSpacing: 18,
        mainAxisSpacing: RejiSpace.xxl,
      ),
      itemCount: projects.length,
      itemBuilder: (context, index) => DeleteMenu(
        name: projects[index].title,
        note: HomeStrings.deleteNote,
        onDelete: () => onDelete(projects[index]),
        child: ProjectCard(
          projects[index],
          onTap: () => _open(context, projects[index]),
        ),
      ),
    );
  }

  void _open(BuildContext context, Project project) => Navigator.push(
    context,
    rejiRoute<void>(
      project.status == ProjectStatus.recording
          ? ProductionView(project: project)
          : project.output == VideoOutput.storeShots
          ? ShotsView(project: project)
          : EditView(project: project),
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Text(
      text,
      style: RejiText.body.copyWith(color: context.reji.textMuted),
    ),
  );
}

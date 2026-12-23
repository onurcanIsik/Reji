import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app/screen_bar.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/apps_strings.dart';
import '../../../core/theme/reji_theme.dart';
import '../../home/repo/home_provider.dart';
import '../../new_video/view/start_video.dart';
import '../repo/apps_provider.dart';
import '../widgets/app_details.dart';
import '../widgets/app_list.dart';

class AppsView extends ConsumerWidget {
  const AppsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appsProvider);
    final notifier = ref.read(appsProvider.notifier);
    final projects = ref.watch(homeProvider.select((s) => s.projects));
    final app = state.selected;

    final counts = <String, int>{};
    for (final project in projects) {
      counts.update(project.app, (count) => count + 1, ifAbsent: () => 1);
    }

    return Column(
      children: [
        ScreenBar(
          title: AppStrings.apps,
          actions: [
            if (app != null)
              FilledButton(
                onPressed: () => startVideo(context, ref, app: app.project),
                child: Text(AppsStrings.makeVideoFor(app.name)),
              ),
          ],
        ),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 302,
                decoration: BoxDecoration(
                  border: Border(right: BorderSide(color: context.reji.line)),
                ),
                child: AppList(
                  state: state,
                  projectCounts: counts,
                  onSelected: notifier.select,
                  onAdd: notifier.addApp,
                  onDelete: notifier.delete,
                ),
              ),
              if (app != null)
                Expanded(
                  child: AppDetails(
                    key: ValueKey(app.id),
                    app: app,
                    notifier: notifier,
                  ),
                )
              else if (!state.isLoading && state.failure == null)
                Expanded(
                  child: Center(
                    child: Text(
                      AppsStrings.empty,
                      style: RejiText.body.copyWith(
                        color: context.reji.textMuted,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

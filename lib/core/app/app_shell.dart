import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../features/apps/view/apps_view.dart';
import '../../features/home/view/home_view.dart';
import '../../features/settings/view/settings_view.dart';
import '../../features/shots/view/shot_projects_view.dart';
import 'app_section.dart';
import 'app_sidebar.dart';

class AppShell extends HookWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final section = useState(AppSection.projects);

    return Scaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSidebar(
            selected: section.value,
            onSelected: (value) => section.value = value,
          ),
          Expanded(
            child: switch (section.value) {
              AppSection.projects => const HomeView(),
              AppSection.storeShots => const ShotProjectsView(),
              AppSection.apps => const AppsView(),
              AppSection.settings => const SettingsView(),
            },
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/constants/apps_strings.dart';
import '../../../core/models/app_profile.dart';
import '../../../core/theme/reji_theme.dart';
import '../../../core/widgets/app_icon_view.dart';
import '../../../core/widgets/delete_menu.dart';
import '../repo/apps_state.dart';

class AppList extends StatelessWidget {
  const AppList({
    super.key,
    required this.state,
    required this.projectCounts,
    required this.onSelected,
    required this.onAdd,
    required this.onDelete,
  });

  final AppsState state;
  final Map<String, int> projectCounts;
  final ValueChanged<int> onSelected;
  final VoidCallback onAdd;
  final ValueChanged<AppProfile> onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
      children: [
        for (final (index, app) in state.apps.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: DeleteMenu(
              name: app.name,
              note: AppsStrings.deleteNote(projectCounts[app.name] ?? 0),
              onDelete: () => onDelete(app),
              child: _AppRow(
                app: app,
                projectCount: projectCounts[app.name] ?? 0,
                selected: index == state.selectedIndex,
                onTap: () => onSelected(index),
              ),
            ),
          ),
        const SizedBox(height: RejiSpace.sm),
        OutlinedButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add, size: RejiSize.icon),
          label: const Text(AppsStrings.addApp),
        ),
        if (state.failure case final failure?)
          Padding(
            padding: const EdgeInsets.only(top: RejiSpace.sm),
            child: Text(
              failure.message,
              style: RejiText.caption.copyWith(color: context.reji.recording),
            ),
          ),
      ],
    );
  }
}

class _AppRow extends StatelessWidget {
  const _AppRow({
    required this.app,
    required this.projectCount,
    required this.selected,
    required this.onTap,
  });

  final AppProfile app;
  final int projectCount;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;
    final radius = BorderRadius.circular(RejiRadius.control);

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.selected : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            child: Row(
              spacing: 10,
              children: [
                AppIconView(
                  name: app.name,
                  size: 30,
                  iconPath: app.project.iconPath,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app.name,
                        style: RejiText.bodyStrong,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        AppsStrings.projectCount(projectCount),
                        style: RejiText.caption.copyWith(color: c.textMuted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

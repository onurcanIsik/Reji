import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/constants/apps_strings.dart';
import '../../../core/models/app_profile.dart';
import '../../../core/models/shot.dart';
import '../../../core/theme/reji_theme.dart';
import '../../../core/utils/paths.dart';
import '../../../core/widgets/app_icon_view.dart';
import '../../../core/widgets/reji_select.dart';
import '../../../core/widgets/reji_text_field.dart';
import '../../../core/widgets/settings_group.dart';
import '../repo/apps_provider.dart';
import 'media_grid.dart';

class AppDetails extends StatelessWidget {
  const AppDetails({super.key, required this.app, required this.notifier});

  final AppProfile app;
  final AppsNotifier notifier;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 24),
      children: [
        _Header(app),
        const SizedBox(height: RejiSpace.xxl),
        SettingsGroup(
          title: AppStrings.project,
          rows: [
            SettingsRow(
              title: AppsStrings.projectFolder,
              subtitle: displayPath(app.project.path),
              trailing: OutlinedButton(
                onPressed: notifier.changeFolder,
                child: const Text(AppStrings.change),
              ),
            ),
          ],
        ),
        SettingsGroup(
          title: AppsStrings.brand,
          rows: [
            SettingsRow(
              title: AppsStrings.videoFont,
              subtitle: AppsStrings.videoFontNote,
              trailing: RejiSelect(
                width: 200,
                options: {
                  for (final font in ShotFont.values) font.family: font.family,
                },
                selected: ShotFont.known(app.font),
                onSelected: notifier.setFont,
              ),
            ),
            SettingsRow(
              title: AppsStrings.turkishSlogan,
              trailing: RejiTextField(
                width: 340,
                hint: AppsStrings.sloganHint,
                initialValue: app.sloganTr,
                onChanged: notifier.setSloganTr,
              ),
            ),
            SettingsRow(
              title: AppsStrings.englishSlogan,
              trailing: RejiTextField(
                width: 340,
                hint: AppsStrings.sloganHint,
                initialValue: app.sloganEn,
                onChanged: notifier.setSloganEn,
              ),
            ),
          ],
        ),
        MediaGrid(app.media),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.app);

  final AppProfile app;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: RejiSpace.lg,
      children: [
        AppIconView(name: app.name, size: 60, iconPath: app.project.iconPath),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(app.name, style: RejiText.title),
              Text(
                app.project.summary,
                style: RejiText.body.copyWith(color: context.reji.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

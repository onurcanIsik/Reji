import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/labels.dart';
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
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 24),
      children: [
        _Header(app),
        const SizedBox(height: RejiSpace.xxl),
        SettingsGroup(
          title: l10n.project,
          rows: [
            SettingsRow(
              title: l10n.appsProjectFolder,
              subtitle: displayPath(app.project.path),
              trailing: OutlinedButton(
                onPressed: notifier.changeFolder,
                child: Text(l10n.change),
              ),
            ),
          ],
        ),
        SettingsGroup(
          title: l10n.appsBrand,
          rows: [
            SettingsRow(
              title: l10n.appsVideoFont,
              subtitle: l10n.appsVideoFontNote,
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
              title: l10n.appsTurkishSlogan,
              trailing: RejiTextField(
                width: 340,
                hint: l10n.appsSloganHint,
                initialValue: app.sloganTr,
                onChanged: notifier.setSloganTr,
              ),
            ),
            SettingsRow(
              title: l10n.appsEnglishSlogan,
              trailing: RejiTextField(
                width: 340,
                hint: l10n.appsSloganHint,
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
                app.project.summary(context.l10n),
                style: RejiText.body.copyWith(color: context.reji.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

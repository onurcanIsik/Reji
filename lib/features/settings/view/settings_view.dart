import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reji_core/reji_core.dart';

import '../../../core/app/screen_bar.dart';
import '../../../core/constants/app_names.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/reji_theme.dart';
import '../../../core/utils/paths.dart';
import '../../../core/widgets/copy_button.dart';
import '../../../core/widgets/reji_select.dart';
import '../../../core/widgets/reji_switch.dart';
import '../../../core/widgets/settings_group.dart';
import '../../claude/repo/claude_provider.dart';
import '../../claude/services/i_claude_service.dart';
import '../../production/services/i_voice_service.dart';
import '../repo/settings_provider.dart';
import '../repo/settings_repo.dart';
import '../repo/settings_state.dart';
import '../repo/voice_provider.dart';

class SettingsView extends ConsumerWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    final claude = ref.watch(claudeProvider);
    final voice = ref.watch(voiceProvider);

    final groups = [
      SettingsGroup(
        title: l10n.settingsConnection,
        rows: [
          SettingsRow(
            title: AppNames.claudeCode,
            subtitle: l10n.settingsPrivacy,
            trailing: StatusLabel(switch (claude.setup) {
              ClaudeSetup.checking => l10n.settingsChecking,
              ClaudeSetup.ready => l10n.ready,
              ClaudeSetup.noClaude => l10n.settingsNotInstalled,
              ClaudeSetup.noBridge => l10n.bridgeMissing,
            }, active: claude.setup == ClaudeSetup.ready),
          ),
          SettingsRow(
            title: SettingsRepo.mcpCommand,
            titleStyle: RejiText.mono,
            subtitle: l10n.settingsTerminalNote,
            trailing: CopyButton(SettingsRepo.mcpCommand),
          ),
        ],
      ),
      SettingsGroup(
        title: l10n.settingsPermissions,
        rows: [
          for (final permission in ClaudePermission.values)
            SettingsRow(
              title: permission.title(l10n),
              subtitle: permission.description(l10n),
              trailing: RejiSwitch(
                label: permission.title(l10n),
                value: state.permissions.contains(permission),
                onChanged: (allowed) =>
                    notifier.setPermission(permission, allowed),
              ),
            ),
        ],
      ),
      SettingsGroup(
        title: l10n.settingsTools,
        rows: [
          for (final tool in LocalTool.values)
            SettingsRow(
              title: tool.label(l10n),
              subtitle: tool.purpose(l10n),
              trailing: StatusLabel(switch (claude.tools[tool]) {
                true => l10n.ready,
                false => l10n.settingsNotInstalled,
                null => l10n.settingsChecking,
              }, active: claude.tools[tool] ?? false),
            ),
          SettingsRow(
            title: l10n.settingsOutputFolder,
            subtitle: displayPath(state.outputFolder),
            trailing: OutlinedButton(
              onPressed: notifier.changeOutputFolder,
              child: Text(l10n.change),
            ),
          ),
        ],
      ),
      SettingsGroup(
        title: l10n.settingsVoiceover,
        rows: [
          SettingsRow(
            title: l10n.settingsVoiceover,
            subtitle: state.voice.description(l10n),
            trailing: RejiSelect(
              width: 200,
              options: {for (final v in VoiceOption.values) v: v.label(l10n)},
              selected: state.voice,
              onSelected: notifier.setVoice,
            ),
          ),
          if (state.voice == VoiceOption.natural) ...[
            SettingsRow(
              title: l10n.settingsVoiceModel,
              subtitle: voice.error ?? l10n.settingsVoiceModelNote,
              trailing: _VoiceModel(voice),
            ),
            if (voice.setup == VoiceSetup.ready)
              SettingsRow(
                title: l10n.settingsCharacter,
                subtitle: l10n.settingsCharacterNote,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: RejiSpace.sm,
                  children: [
                    OutlinedButton(
                      onPressed: voice.isSpeaking
                          ? null
                          : ref.read(voiceProvider.notifier).playSample,
                      child: Text(
                        voice.isSpeaking
                            ? l10n.settingsPreparing
                            : l10n.settingsListen,
                      ),
                    ),
                    RejiSelect(
                      width: 200,
                      options: {
                        for (final v in VoiceCharacter.values) v: v.label(l10n),
                      },
                      selected: state.character,
                      onSelected: notifier.setCharacter,
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
      SettingsGroup(
        title: l10n.settingsGeneral,
        rows: [
          SettingsRow(
            title: l10n.settingsInterfaceLanguage,
            trailing: RejiSelect<Locale?>(
              width: 200,
              options: {
                null: l10n.settingsSystemLanguage,
                for (final locale in AppLocalizations.supportedLocales)
                  locale: lookupAppLocalizations(locale).languageName,
              },
              selected: state.locale,
              onSelected: notifier.setLocale,
            ),
          ),
          SettingsRow(
            title: '${AppNames.reji} ${SettingsRepo.version}',
            subtitle: l10n.settingsLicense,
            trailing: OutlinedButton(
              onPressed: notifier.openRepository,
              child: Text(l10n.settingsOpenGithub),
            ),
          ),
        ],
      ),
    ];

    return Column(
      children: [
        ScreenBar(title: l10n.settings),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 740),
                child: Column(
                  children: [
                    if (state.failure case final failure?)
                      Padding(
                        padding: const EdgeInsets.only(bottom: RejiSpace.lg),
                        child: Text(
                          failure.message,
                          style: RejiText.body.copyWith(
                            color: context.reji.recording,
                          ),
                        ),
                      ),
                    ...groups,
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _VoiceModel extends ConsumerWidget {
  const _VoiceModel(this.voice);

  final VoiceState voice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final notifier = ref.read(voiceProvider.notifier);
    return switch (voice.setup) {
      VoiceSetup.checking => StatusLabel(l10n.settingsChecking, active: false),
      VoiceSetup.unsupported => StatusLabel(
        l10n.settingsNeedsAppleSilicon,
        active: false,
      ),
      VoiceSetup.noTools => StatusLabel(l10n.settingsNeedsUv, active: false),
      VoiceSetup.ready => StatusLabel(l10n.ready, active: true),
      VoiceSetup.missing => OutlinedButton(
        onPressed: notifier.install,
        child: Text(l10n.settingsDownload),
      ),
      VoiceSetup.installing => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: RejiSpace.sm,
        children: [
          Text(
            l10n.settingsDownloading((voice.progress * 100).floor()),
            style: RejiText.body,
          ),
          OutlinedButton(onPressed: notifier.cancel, child: Text(l10n.cancel)),
        ],
      ),
    };
  }
}

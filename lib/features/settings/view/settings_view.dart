import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reji_core/reji_core.dart';

import '../../../core/app/screen_bar.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/settings_strings.dart';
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
    final state = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    final claude = ref.watch(claudeProvider);
    final voice = ref.watch(voiceProvider);

    final groups = [
      SettingsGroup(
        title: SettingsStrings.connection,
        rows: [
          SettingsRow(
            title: AppStrings.claudeCode,
            subtitle: SettingsStrings.privacy,
            trailing: StatusLabel(switch (claude.setup) {
              ClaudeSetup.checking => SettingsStrings.checking,
              ClaudeSetup.ready => AppStrings.ready,
              ClaudeSetup.noClaude => SettingsStrings.notInstalled,
              ClaudeSetup.noBridge => AppStrings.bridgeMissing,
            }, active: claude.setup == ClaudeSetup.ready),
          ),
          SettingsRow(
            title: SettingsRepo.mcpCommand,
            titleStyle: RejiText.mono,
            subtitle: SettingsStrings.terminalNote,
            trailing: CopyButton(SettingsRepo.mcpCommand),
          ),
        ],
      ),
      SettingsGroup(
        title: SettingsStrings.permissions,
        rows: [
          for (final permission in ClaudePermission.values)
            SettingsRow(
              title: permission.title,
              subtitle: permission.description,
              trailing: RejiSwitch(
                label: permission.title,
                value: state.permissions.contains(permission),
                onChanged: (allowed) =>
                    notifier.setPermission(permission, allowed),
              ),
            ),
        ],
      ),
      SettingsGroup(
        title: SettingsStrings.tools,
        rows: [
          for (final tool in LocalTool.values)
            SettingsRow(
              title: tool.label,
              subtitle: tool.purpose,
              trailing: StatusLabel(switch (claude.tools[tool]) {
                true => AppStrings.ready,
                false => SettingsStrings.notInstalled,
                null => SettingsStrings.checking,
              }, active: claude.tools[tool] ?? false),
            ),
          SettingsRow(
            title: SettingsStrings.outputFolder,
            subtitle: displayPath(state.outputFolder),
            trailing: OutlinedButton(
              onPressed: notifier.changeOutputFolder,
              child: const Text(AppStrings.change),
            ),
          ),
        ],
      ),
      SettingsGroup(
        title: SettingsStrings.voiceover,
        rows: [
          SettingsRow(
            title: SettingsStrings.voiceover,
            subtitle: state.voice.description,
            trailing: RejiSelect(
              width: 200,
              options: {for (final v in VoiceOption.values) v: v.label},
              selected: state.voice,
              onSelected: notifier.setVoice,
            ),
          ),
          if (state.voice == VoiceOption.natural) ...[
            SettingsRow(
              title: SettingsStrings.voiceModel,
              subtitle: voice.error ?? SettingsStrings.voiceModelNote,
              trailing: _VoiceModel(voice),
            ),
            if (voice.setup == VoiceSetup.ready)
              SettingsRow(
                title: SettingsStrings.character,
                subtitle: SettingsStrings.characterNote,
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
                            ? SettingsStrings.preparing
                            : SettingsStrings.listen,
                      ),
                    ),
                    RejiSelect(
                      width: 200,
                      options: {
                        for (final v in VoiceCharacter.values) v: v.label,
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
        title: SettingsStrings.general,
        rows: [
          SettingsRow(
            title: SettingsStrings.version(SettingsRepo.version),
            subtitle: SettingsStrings.license,
            trailing: OutlinedButton(
              onPressed: notifier.openRepository,
              child: const Text(SettingsStrings.openGithub),
            ),
          ),
        ],
      ),
    ];

    return Column(
      children: [
        const ScreenBar(title: AppStrings.settings),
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
    final notifier = ref.read(voiceProvider.notifier);
    return switch (voice.setup) {
      VoiceSetup.checking => const StatusLabel(
        SettingsStrings.checking,
        active: false,
      ),
      VoiceSetup.unsupported => const StatusLabel(
        SettingsStrings.needsAppleSilicon,
        active: false,
      ),
      VoiceSetup.noTools => const StatusLabel(
        SettingsStrings.needsUv,
        active: false,
      ),
      VoiceSetup.ready => const StatusLabel(AppStrings.ready, active: true),
      VoiceSetup.missing => OutlinedButton(
        onPressed: notifier.install,
        child: const Text(SettingsStrings.download),
      ),
      VoiceSetup.installing => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: RejiSpace.sm,
        children: [
          Text(
            SettingsStrings.downloading(voice.progress),
            style: RejiText.body,
          ),
          OutlinedButton(
            onPressed: notifier.cancel,
            child: const Text(AppStrings.cancel),
          ),
        ],
      ),
    };
  }
}

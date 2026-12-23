import 'dart:ui';

import 'package:equatable/equatable.dart';
import 'package:reji_core/reji_core.dart';

import '../../../core/failure.dart';
import '../../../core/l10n/l10n.dart';
import '../../production/services/i_voice_service.dart';

enum ClaudePermission {
  readCode,
  useSimulator,
  skipScriptReview;

  String title(AppLocalizations l10n) => switch (this) {
    readCode => l10n.settingsReadCode,
    useSimulator => l10n.settingsUseSimulator,
    skipScriptReview => l10n.settingsSkipScriptReview,
  };

  String description(AppLocalizations l10n) => switch (this) {
    readCode => l10n.settingsReadCodeNote,
    useSimulator => l10n.settingsUseSimulatorNote,
    skipScriptReview => l10n.settingsSkipScriptReviewNote,
  };
}

extension LocalToolLabel on LocalTool {
  String label(AppLocalizations l10n) => switch (this) {
    LocalTool.simulator => l10n.settingsSimulator,
    LocalTool.flutter => 'Flutter',
    LocalTool.ffmpeg => 'FFmpeg',
  };

  String purpose(AppLocalizations l10n) => switch (this) {
    LocalTool.simulator => l10n.settingsSimulatorPurpose,
    LocalTool.flutter => l10n.settingsFlutterPurpose,
    LocalTool.ffmpeg => l10n.settingsFfmpegPurpose,
  };
}

enum VoiceOption {
  natural,
  mac,
  off;

  String label(AppLocalizations l10n) => switch (this) {
    natural => l10n.settingsNaturalVoice,
    mac => l10n.settingsMacVoice,
    off => l10n.settingsVoiceOff,
  };

  String description(AppLocalizations l10n) => switch (this) {
    natural => l10n.settingsNaturalVoiceNote,
    mac => l10n.settingsMacVoiceNote,
    off => l10n.settingsVoiceOffNote,
  };
}

class SettingsState extends Equatable {
  const SettingsState({
    required this.outputFolder,
    this.locale,
    this.permissions = const {
      ClaudePermission.readCode,
      ClaudePermission.useSimulator,
    },
    this.voice = VoiceOption.natural,
    this.character = VoiceCharacter.defne,
    this.failure,
  });

  final String outputFolder;

  /// Language of the interface. Null follows the system.
  final Locale? locale;
  final Set<ClaudePermission> permissions;
  final VoiceOption voice;
  final VoiceCharacter character;
  final Failure? failure;

  SettingsState copyWith({
    String? outputFolder,
    Locale? Function()? locale,
    Set<ClaudePermission>? permissions,
    VoiceOption? voice,
    VoiceCharacter? character,
    Failure? Function()? failure,
  }) => SettingsState(
    outputFolder: outputFolder ?? this.outputFolder,
    locale: locale != null ? locale() : this.locale,
    permissions: permissions ?? this.permissions,
    voice: voice ?? this.voice,
    character: character ?? this.character,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [
    outputFolder,
    locale,
    permissions,
    voice,
    character,
    failure,
  ];
}

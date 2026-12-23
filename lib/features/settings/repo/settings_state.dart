import 'package:equatable/equatable.dart';
import 'package:reji_core/reji_core.dart';

import '../../../core/constants/settings_strings.dart';
import '../../../core/failure.dart';
import '../../production/services/i_voice_service.dart';

enum ClaudePermission {
  readCode(SettingsStrings.readCode, SettingsStrings.readCodeNote),
  useSimulator(SettingsStrings.useSimulator, SettingsStrings.useSimulatorNote),
  skipScriptReview(
    SettingsStrings.skipScriptReview,
    SettingsStrings.skipScriptReviewNote,
  );

  const ClaudePermission(this.title, this.description);

  final String title;
  final String description;
}

extension LocalToolText on LocalTool {
  String get label => switch (this) {
    LocalTool.simulator => SettingsStrings.simulator,
    LocalTool.flutter => SettingsStrings.flutter,
    LocalTool.ffmpeg => SettingsStrings.ffmpeg,
  };

  String get purpose => switch (this) {
    LocalTool.simulator => SettingsStrings.simulatorPurpose,
    LocalTool.flutter => SettingsStrings.flutterPurpose,
    LocalTool.ffmpeg => SettingsStrings.ffmpegPurpose,
  };
}

enum VoiceOption {
  natural(SettingsStrings.naturalVoice, SettingsStrings.naturalVoiceNote),
  mac(SettingsStrings.macVoice, SettingsStrings.macVoiceNote),
  off(SettingsStrings.voiceOff, SettingsStrings.voiceOffNote);

  const VoiceOption(this.label, this.description);

  final String label;
  final String description;
}

class SettingsState extends Equatable {
  const SettingsState({
    required this.outputFolder,
    this.permissions = const {
      ClaudePermission.readCode,
      ClaudePermission.useSimulator,
    },
    this.voice = VoiceOption.natural,
    this.character = VoiceCharacter.defne,
    this.failure,
  });

  final String outputFolder;
  final Set<ClaudePermission> permissions;
  final VoiceOption voice;
  final VoiceCharacter character;
  final Failure? failure;

  SettingsState copyWith({
    String? outputFolder,
    Set<ClaudePermission>? permissions,
    VoiceOption? voice,
    VoiceCharacter? character,
    Failure? Function()? failure,
  }) => SettingsState(
    outputFolder: outputFolder ?? this.outputFolder,
    permissions: permissions ?? this.permissions,
    voice: voice ?? this.voice,
    character: character ?? this.character,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [
    outputFolder,
    permissions,
    voice,
    character,
    failure,
  ];
}

import '../../../core/l10n/l10n.dart';
import '../../../core/models/video_brief.dart';

/// Who reads. The voices are made up and belong to nobody.
enum VoiceCharacter {
  defne(
    'A young woman with a warm, friendly and natural voice, smiling, speaking '
    'like in a modern app commercial',
  ),
  mert(
    'A man in his early thirties with a low-pitched masculine voice, warm, '
    'confident and natural, speaking like in a modern app commercial',
  ),
  derya(
    'An energetic and cheerful young woman, bright and lively voice, excited '
    'to tell a friend about something new',
  ),
  kaan(
    'A calm middle-aged man with a deep, soft and trustworthy voice, speaking '
    'slowly like a documentary narrator',
  );

  const VoiceCharacter(this.description);

  /// Read by the voice model.
  final String description;

  String label(AppLocalizations l10n) => switch (this) {
    defne => l10n.settingsDefne,
    mert => l10n.settingsMert,
    derya => l10n.settingsDerya,
    kaan => l10n.settingsKaan,
  };
}

/// Reads text aloud into a file. Failures are a `ProgramException`.
abstract interface class IVoiceService {
  Future<void> speak(
    String text,
    VideoLanguage language,
    String output, {
    VoiceCharacter character,
  });
}

/// A voice that sounds like a person. It is downloaded once and then works
/// without the internet.
abstract interface class INaturalVoiceService implements IVoiceService {
  /// Whether this Mac can run it.
  Future<bool> get isSupported;

  /// Whether `uv`, which runs the voice model, is on this Mac.
  Future<bool> get hasTools;

  Future<bool> get isInstalled;

  /// Reports the progress from 0 to 1. Cancelling stops the download, and the
  /// next one goes on from there.
  Stream<double> install();

  void stop();
}

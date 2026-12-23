import 'package:path/path.dart' as p;

import '../../../core/l10n/l10n.dart';
import '../../../core/models/timeline.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/services/i_program_service.dart';
import '../../../core/services/project_folder.dart';
import '../../export/services/i_render_service.dart';
import '../../settings/repo/settings_repo.dart';
import '../../settings/repo/settings_state.dart';
import '../services/i_voice_service.dart';

/// Turns texts into sound files with the voice from the settings.
class NarrationRepo {
  const NarrationRepo(this._settings, this._natural, this._mac, this._render);

  final SettingsRepo _settings;
  final INaturalVoiceService _natural;
  final IVoiceService _mac;
  final IRenderService _render;

  Future<SettingsState> get _choices async => (await _settings.getSettings())
      .fold((failure) => throw ProgramException(failure.message), (s) => s);

  /// Null when the voice is turned off.
  Future<MediaKind?> get kind async => switch ((await _choices).voice) {
    VoiceOption.off => null,
    VoiceOption.natural when await _natural.isInstalled => MediaKind.speech,
    _ => MediaKind.voice,
  };

  /// Fails with a [ProgramException].
  Future<MediaItem> make(
    int projectId,
    String text,
    VideoLanguage language,
  ) async {
    final kind = await this.kind;
    if (kind == null) throw ProgramException(L10n.current.settingsVoiceIsOff);
    final stamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final name = 'ses-${language.name}-$stamp.wav';
    final path = p.join(await projectSubfolder(projectId, 'sounds'), name);
    await (kind == MediaKind.speech ? _natural : _mac).speak(
      text,
      language,
      path,
      character: (await _choices).character,
    );
    final length = await _render.measure(path);
    if (length == null) {
      throw ProgramException(L10n.current.settingsVoiceUnreadable);
    }
    return MediaItem(name: name, kind: kind, path: path, length: length);
  }
}

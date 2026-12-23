import 'dart:io';

import '../../../core/models/video_brief.dart';
import '../../../core/services/i_program_service.dart';
import 'i_voice_service.dart';

/// Uses the voices of macOS. Apple does not allow publishing them.
class VoiceService implements IVoiceService {
  const VoiceService(this._programs);

  final IProgramService _programs;

  static final _line = RegExp(r'^(.+?)\s+([a-z]{2}_[A-Z]{2})\s+#');
  static final _better = RegExp('premium|enhanced|geliştirilmiş|yüksek');

  @override
  Future<void> speak(
    String text,
    VideoLanguage language,
    String output, {
    VoiceCharacter character = VoiceCharacter.defne,
  }) async {
    final voice = pickVoice(await _programs.run('say', ['-v', '?']), language);
    if (voice == null) {
      throw ProgramException('No voice for ${language.name} on this Mac.');
    }
    final folder = await Directory.systemTemp.createTemp('reji_voice');
    try {
      final script = File('${folder.path}/text.txt');
      final raw = '${folder.path}/voice.aiff';
      await script.writeAsString(text);
      await _programs.run('say', ['-v', voice, '-f', script.path, '-o', raw]);
      await _programs.run('ffmpeg', [
        ...['-v', 'error', '-y', '-i', raw],
        '-af',
        'silenceremove=start_periods=1:start_threshold=-50dB,'
            'loudnorm=I=-14:TP=-1.5',
        ...['-ar', '48000', '-ac', '1', output],
      ]);
    } finally {
      await folder.delete(recursive: true);
    }
  }

  /// Prefers the better voices that the user can download in System Settings.
  static String? pickVoice(String list, VideoLanguage language) {
    final (locale, usual) = language == VideoLanguage.en
        ? ('en_US', 'Samantha')
        : ('tr_TR', 'Yelda');
    final names = [
      for (final line in list.split('\n'))
        if (_line.firstMatch(line) case final match?
            when match.group(2) == locale)
          match.group(1)!,
    ];
    return names
            .where((name) => _better.hasMatch(name.toLowerCase()))
            .firstOrNull ??
        names.where((name) => name.startsWith(usual)).firstOrNull ??
        names.firstOrNull;
  }
}

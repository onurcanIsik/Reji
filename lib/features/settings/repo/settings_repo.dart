import 'package:dartz/dartz.dart';
import 'package:file_selector/file_selector.dart';
import 'package:sqflite/sqflite.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/failure.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/services/i_storage_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/utils/bridge_path.dart';
import '../../production/services/i_voice_service.dart';
import 'settings_state.dart';

class SettingsRepo {
  const SettingsRepo(this._storage);

  final IStorageService _storage;

  static const version = '0.1.0';
  static final mcpCommand =
      'claude mcp add --scope user reji -- '
      '${bundledBridge()?.replaceAll(' ', r'\ ') ?? 'reji-mcp'}';
  static const _outputFolder = 'output_folder';
  static const _language = 'language';
  static const _permissions = 'permissions';
  static const _voice = 'voice';
  static const _character = 'voice_character';
  static final _repository = Uri.https('github.com', '/onurcanIsik/Reji');

  static const defaults = SettingsState(outputFolder: '~/Movies/Reji');

  Future<Either<Failure, SettingsState>> getSettings() =>
      _storage.run((db) async {
        final stored = {
          for (final row in await db.query('settings'))
            row['key']! as String: row['value']! as String,
        };
        final permissions = stored[_permissions]?.split(',');
        return defaults.copyWith(
          outputFolder: stored[_outputFolder],
          locale: () => AppLocalizations.supportedLocales
              .where((locale) => locale.languageCode == stored[_language])
              .firstOrNull,
          permissions: permissions == null
              ? null
              : {
                  for (final permission in ClaudePermission.values)
                    if (permissions.contains(permission.name)) permission,
                },
          voice: VoiceOption.values.asNameMap()[stored[_voice]],
          character: VoiceCharacter.values.asNameMap()[stored[_character]],
        );
      });

  Future<Either<Failure, Unit>> save(SettingsState settings) =>
      _storage.run((db) async {
        final values = {
          _outputFolder: settings.outputFolder,
          _language: settings.locale?.languageCode ?? '',
          _permissions: settings.permissions.map((p) => p.name).join(','),
          _voice: settings.voice.name,
          _character: settings.character.name,
        };
        final batch = db.batch();
        for (final MapEntry(:key, :value) in values.entries) {
          batch.insert('settings', {
            'key': key,
            'value': value,
          }, conflictAlgorithm: ConflictAlgorithm.replace);
        }
        await batch.commit(noResult: true);
        return unit;
      });

  Future<String?> pickFolder() =>
      getDirectoryPath(confirmButtonText: L10n.current.select);

  Future<void> openRepository() => launchUrl(_repository);
}

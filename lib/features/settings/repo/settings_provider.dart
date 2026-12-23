import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/storage_service.dart';
import '../../production/services/i_voice_service.dart';
import 'settings_repo.dart';
import 'settings_state.dart';

final settingsRepoProvider = Provider(
  (ref) => SettingsRepo(ref.watch(storageServiceProvider)),
);

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<SettingsState> {
  late Future<void> _loaded;

  @override
  SettingsState build() {
    _loaded = Future.microtask(_load);
    return SettingsRepo.defaults;
  }

  /// The settings as they were saved, also right after the start.
  Future<SettingsState> get saved async {
    await _loaded;
    return state;
  }

  Future<void> _load() async {
    final result = await ref.read(settingsRepoProvider).getSettings();
    if (!ref.mounted) return;
    state = result.fold(
      (failure) => state.copyWith(failure: () => failure),
      (settings) => settings,
    );
  }

  Future<void> setPermission(ClaudePermission permission, bool allowed) =>
      _change((s) {
        final permissions = {...s.permissions};
        allowed ? permissions.add(permission) : permissions.remove(permission);
        return s.copyWith(permissions: permissions);
      });

  /// Null follows the system.
  Future<void> setLocale(Locale? value) =>
      _change((s) => s.copyWith(locale: () => value));

  Future<void> setVoice(VoiceOption value) =>
      _change((s) => s.copyWith(voice: value));

  Future<void> setCharacter(VoiceCharacter value) =>
      _change((s) => s.copyWith(character: value));

  Future<void> changeOutputFolder() async {
    final path = await ref.read(settingsRepoProvider).pickFolder();
    if (path != null) await _change((s) => s.copyWith(outputFolder: path));
  }

  Future<void> openRepository() =>
      ref.read(settingsRepoProvider).openRepository();

  Future<void> _change(SettingsState Function(SettingsState s) change) async {
    // Saving before the first read would overwrite the stored choices.
    await _loaded;
    state = change(state);
    final result = await ref.read(settingsRepoProvider).save(state);
    if (!ref.mounted) return;
    state = state.copyWith(failure: () => result.fold((f) => f, (_) => null));
  }
}

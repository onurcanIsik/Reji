import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/failure.dart';
import '../../../core/models/app_profile.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/services/storage_service.dart';
import '../../claude/repo/claude_provider.dart';
import '../../home/repo/home_provider.dart';
import '../../new_video/repo/new_video_provider.dart';
import 'apps_repo.dart';
import 'apps_state.dart';

final appsRepoProvider = Provider(
  (ref) => AppsRepo(ref.watch(storageServiceProvider)),
);

final appsProvider = NotifierProvider<AppsNotifier, AppsState>(
  AppsNotifier.new,
);

class AppsNotifier extends Notifier<AppsState> {
  @override
  AppsState build() {
    Future.microtask(_load);
    return const AppsState(isLoading: true);
  }

  Future<void> _load() async {
    final result = await ref.read(appsRepoProvider).getApps();
    if (!ref.mounted) return;
    state = result.fold(
      (failure) => state.copyWith(isLoading: false, failure: () => failure),
      (apps) => state.copyWith(isLoading: false, apps: apps),
    );
  }

  void select(int index) =>
      state = state.copyWith(selectedIndex: index, failure: () => null);

  Future<Either<Failure, AppProfile>> save(AppProject project) async {
    final result = await ref.read(appsRepoProvider).add(project);
    result.fold((_) {}, (app) {
      if (state.apps.any((other) => other.id == app.id)) return;
      state = state.copyWith(apps: [...state.apps, app]);
    });
    return result;
  }

  Future<void> addApp() async {
    final project = await _pickProject();
    if (project == null) return;
    (await save(project)).fold(
      _fail,
      (app) => select(state.apps.indexWhere((other) => other.id == app.id)),
    );
  }

  Future<void> changeFolder() async {
    final app = state.selected;
    final project = await _pickProject();
    if (app == null || project == null) return;
    final existing = state.apps.indexWhere(
      (other) => other.project.path == project.path,
    );
    if (existing != -1) return select(existing);

    final result = await ref.read(appsRepoProvider).changeProject(app, project);
    result.fold(_fail, (changed) {
      _replace(changed);
      ref.read(homeProvider.notifier).load();
    });
  }

  Future<void> delete(AppProfile app) async {
    final result = await ref.read(appsRepoProvider).delete(app);
    result.fold(_fail, (projects) {
      projects.forEach(ref.read(claudeProvider.notifier).discard);
      final selected = state.selected;
      final apps = [
        for (final other in state.apps)
          if (other.id != app.id) other,
      ];
      final index = apps.indexWhere((other) => other.id == selected?.id);
      state = state.copyWith(
        apps: apps,
        selectedIndex: index == -1 ? 0 : index,
      );
      ref.read(homeProvider.notifier).load();
    });
  }

  Future<void> setFont(String value) =>
      _update((app) => app.copyWith(font: value));

  Future<void> setSloganTr(String value) =>
      _update((app) => app.copyWith(sloganTr: value));

  Future<void> setSloganEn(String value) =>
      _update((app) => app.copyWith(sloganEn: value));

  Future<void> _update(AppProfile Function(AppProfile app) change) async {
    final app = state.selected;
    if (app == null) return;
    final changed = change(app);
    _replace(changed);
    (await ref.read(appsRepoProvider).update(changed)).fold(_fail, (_) {});
  }

  void _replace(AppProfile changed) => state = state.copyWith(
    apps: [
      for (final app in state.apps)
        if (app.id == changed.id) changed else app,
    ],
  );

  void _fail(Failure failure) => state = state.copyWith(failure: () => failure);

  Future<AppProject?> _pickProject() async {
    final repo = ref.read(newVideoRepoProvider);
    final path = await repo.pickFolder();
    if (path == null) return null;
    final result = await repo.inspect(path);
    return result.fold(
      (failure) {
        _fail(failure);
        return null;
      },
      (project) {
        state = state.copyWith(failure: () => null);
        return project;
      },
    );
  }
}

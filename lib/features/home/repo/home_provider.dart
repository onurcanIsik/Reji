import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/failure.dart';
import '../../../core/models/project.dart';
import '../../../core/models/video_brief.dart';
import '../../../core/services/storage_service.dart';
import '../../apps/repo/apps_provider.dart';
import '../../claude/repo/claude_provider.dart';
import 'home_repo.dart';
import 'home_state.dart';

final homeRepoProvider = Provider(
  (ref) => HomeRepo(ref.watch(storageServiceProvider)),
);

final homeProvider = NotifierProvider<HomeNotifier, HomeState>(
  HomeNotifier.new,
);

class HomeNotifier extends Notifier<HomeState> {
  @override
  HomeState build() {
    Future.microtask(load);
    return const HomeState(isLoading: true);
  }

  Future<void> load() async {
    state = state.copyWith(
      isLoading: state.projects.isEmpty,
      failure: () => null,
    );
    final result = await ref.read(homeRepoProvider).getProjects();
    if (!ref.mounted) return;
    state = result.fold(
      (failure) => state.copyWith(isLoading: false, failure: () => failure),
      (projects) {
        final loaded = state.copyWith(isLoading: false, projects: projects);
        return loaded.apps.contains(loaded.selectedApp)
            ? loaded
            : loaded.copyWith(selectedApp: () => null);
      },
    );
  }

  /// Saves the project folder under the apps too when it is new.
  Future<Either<Failure, Project>> create(VideoBrief brief) async {
    final app = await ref.read(appsProvider.notifier).save(brief.app);
    final result = await app.fold(
      (failure) async => Left<Failure, Project>(failure),
      (app) => ref.read(homeRepoProvider).create(app.id, brief),
    );
    if (result.isRight()) await load();
    return result;
  }

  Future<Either<Failure, Unit>> setStatus(int id, ProjectStatus status) async {
    final result = await ref.read(homeRepoProvider).setStatus(id, status);
    if (result.isRight()) await load();
    return result;
  }

  Future<Either<Failure, Unit>> delete(int id) async {
    final result = await ref.read(homeRepoProvider).delete(id);
    if (result.isRight()) ref.read(claudeProvider.notifier).discard(id);
    if (result.isRight()) await load();
    return result;
  }

  void selectApp(String? app) => state = state.copyWith(selectedApp: () => app);

  void search(String query) => state = state.copyWith(query: query);
}

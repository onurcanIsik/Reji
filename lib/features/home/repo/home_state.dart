import 'package:equatable/equatable.dart';

import '../../../core/failure.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/labels.dart';
import '../../../core/models/project.dart';
import '../../../core/utils/search_key.dart';

class HomeState extends Equatable {
  const HomeState({
    this.isLoading = false,
    this.projects = const [],
    this.failure,
    this.selectedApp,
    this.query = '',
  });

  final bool isLoading;
  final List<Project> projects;
  final Failure? failure;

  /// Null means all apps.
  final String? selectedApp;
  final String query;

  List<Project> get videos => [
    for (final p in projects)
      if (!p.isOnlyShots) p,
  ];

  List<String> get apps => {for (final p in videos) p.app}.toList();

  List<Project> get visibleProjects {
    final key = searchKey(query);
    return [
      for (final p in videos)
        if ((selectedApp == null || p.app == selectedApp) &&
            searchKey('${p.title} ${p.app} ${p.format(L10n.current)}')
                .contains(key))
          p,
    ];
  }

  HomeState copyWith({
    bool? isLoading,
    List<Project>? projects,
    Failure? Function()? failure,
    String? Function()? selectedApp,
    String? query,
  }) => HomeState(
    isLoading: isLoading ?? this.isLoading,
    projects: projects ?? this.projects,
    failure: failure != null ? failure() : this.failure,
    selectedApp: selectedApp != null ? selectedApp() : this.selectedApp,
    query: query ?? this.query,
  );

  @override
  List<Object?> get props => [isLoading, projects, failure, selectedApp, query];
}

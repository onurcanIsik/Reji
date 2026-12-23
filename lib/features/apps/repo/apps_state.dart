import 'package:equatable/equatable.dart';

import '../../../core/failure.dart';
import '../../../core/models/app_profile.dart';

class AppsState extends Equatable {
  const AppsState({
    this.isLoading = false,
    this.apps = const [],
    this.selectedIndex = 0,
    this.failure,
  });

  final bool isLoading;
  final List<AppProfile> apps;
  final int selectedIndex;
  final Failure? failure;

  AppProfile? get selected => apps.elementAtOrNull(selectedIndex);

  AppsState copyWith({
    bool? isLoading,
    List<AppProfile>? apps,
    int? selectedIndex,
    Failure? Function()? failure,
  }) => AppsState(
    isLoading: isLoading ?? this.isLoading,
    apps: apps ?? this.apps,
    selectedIndex: selectedIndex ?? this.selectedIndex,
    failure: failure != null ? failure() : this.failure,
  );

  @override
  List<Object?> get props => [isLoading, apps, selectedIndex, failure];
}

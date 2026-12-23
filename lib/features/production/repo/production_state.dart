import 'package:equatable/equatable.dart';
import 'package:reji_core/reji_core.dart';

import '../../../core/failure.dart';
import '../../../core/models/production_step.dart';
import '../../../core/models/timeline.dart';

class ProductionState extends Equatable {
  const ProductionState({
    this.steps = const [],
    this.activity = const [],
    this.clips = const [],
    this.isPaused = false,
    this.failure,
  });

  final List<ProductionStep> steps;
  final List<ActivityEntry> activity;
  final List<MediaItem> clips;
  final bool isPaused;
  final Failure? failure;

  ProductionStep? get activeStep =>
      steps.where((step) => step.status == StepStatus.active).firstOrNull;

  /// Whether Claude has not touched the project yet.
  bool get isWaiting =>
      steps.every((step) => step.status == StepStatus.pending) &&
      activity.isEmpty;

  ProductionState withFailure(Failure? failure) => ProductionState(
    steps: steps,
    activity: activity,
    clips: clips,
    isPaused: isPaused,
    failure: failure,
  );

  @override
  List<Object?> get props => [steps, activity, clips, isPaused, failure];
}

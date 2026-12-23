import 'package:equatable/equatable.dart';
import 'package:reji_core/reji_core.dart';

class ProductionStep extends Equatable {
  const ProductionStep(
    this.stage, {
    this.status = StepStatus.pending,
    this.detail,
  });

  final ProductionStage stage;
  final StepStatus status;

  /// Null until Claude starts the step.
  final String? detail;

  @override
  List<Object?> get props => [stage, status, detail];
}

class ActivityEntry extends Equatable {
  const ActivityEntry(this.time, this.message, this.source);

  final String time;
  final String message;

  /// The MCP command that produced the entry. Null when the user wrote it.
  final String? source;

  @override
  List<Object?> get props => [time, message, source];
}

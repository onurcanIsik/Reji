import 'package:equatable/equatable.dart';
import 'package:reji_core/reji_core.dart';

import '../constants/production_strings.dart';

extension ProductionStageTitle on ProductionStage {
  String get title => switch (this) {
    ProductionStage.inspect => ProductionStrings.inspect,
    ProductionStage.script => ProductionStrings.script,
    ProductionStage.record => ProductionStrings.record,
    ProductionStage.voice => ProductionStrings.voice,
    ProductionStage.edit => ProductionStrings.edit,
    ProductionStage.review => ProductionStrings.review,
  };
}

class ProductionStep extends Equatable {
  const ProductionStep(
    this.stage, {
    this.status = StepStatus.pending,
    this.detail = ProductionStrings.waiting,
  });

  final ProductionStage stage;
  final StepStatus status;
  final String detail;

  @override
  List<Object?> get props => [stage, status, detail];
}

class ActivityEntry extends Equatable {
  const ActivityEntry(this.time, this.message, this.source);

  final String time;
  final String message;

  /// The MCP command that produced the entry, or who wrote it.
  final String source;

  @override
  List<Object?> get props => [time, message, source];
}

import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

final class ToolFailure extends Failure {
  const ToolFailure(super.message);
}

final class ClaudeFailure extends Failure {
  const ClaudeFailure(super.message);
}

final class ProjectFailure extends Failure {
  const ProjectFailure(super.message);
}

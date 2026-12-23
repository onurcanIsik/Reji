import 'package:equatable/equatable.dart';
import 'package:reji_core/reji_core.dart';

import '../../../core/failure.dart';
import '../services/i_claude_service.dart';

class ClaudeAction extends Equatable {
  const ClaudeAction({
    required this.id,
    required this.work,
    required this.target,
    required this.code,
    required this.startedAt,
    this.endedAt,
  });

  final String id;
  final ClaudeWork work;
  final String target;
  final String code;
  final DateTime startedAt;

  /// Null while it is going on.
  final DateTime? endedAt;

  ClaudeAction end(DateTime time) => ClaudeAction(
    id: id,
    work: work,
    target: target,
    code: code,
    startedAt: startedAt,
    endedAt: time,
  );

  @override
  List<Object?> get props => [id, work, target, code, startedAt, endedAt];
}

class ClaudeState extends Equatable {
  const ClaudeState({
    this.setup = ClaudeSetup.checking,
    this.isPortTaken = false,
    this.minutesSinceCall,
    this.tools = const {},
    this.running = const {},
    this.failures = const {},
    this.lastEdit,
    this.actions = const {},
  });

  final ClaudeSetup setup;
  final bool isPortTaken;

  /// Null until Claude calls something.
  final int? minutesSinceCall;

  /// Empty until checked.
  final Map<LocalTool, bool> tools;

  /// Ids of the projects that Claude is working on.
  final Set<int> running;

  /// Why Claude stopped, by project id.
  final Map<int, Failure> failures;

  /// The project that Claude is about to edit. The count tells apart two edits
  /// in a row.
  final ({int projectId, int count})? lastEdit;

  /// What Claude did last in each running project, oldest first.
  final Map<int, List<ClaudeAction>> actions;

  ClaudeState copyWith({
    ClaudeSetup? setup,
    bool? isPortTaken,
    int? minutesSinceCall,
    Map<LocalTool, bool>? tools,
    Set<int>? running,
    Map<int, Failure>? failures,
    ({int projectId, int count})? lastEdit,
    Map<int, List<ClaudeAction>>? actions,
  }) => ClaudeState(
    setup: setup ?? this.setup,
    isPortTaken: isPortTaken ?? this.isPortTaken,
    minutesSinceCall: minutesSinceCall ?? this.minutesSinceCall,
    tools: tools ?? this.tools,
    running: running ?? this.running,
    failures: failures ?? this.failures,
    lastEdit: lastEdit ?? this.lastEdit,
    actions: actions ?? this.actions,
  );

  @override
  List<Object?> get props => [
    setup,
    isPortTaken,
    minutesSinceCall,
    tools,
    running,
    failures,
    lastEdit,
    actions,
  ];
}

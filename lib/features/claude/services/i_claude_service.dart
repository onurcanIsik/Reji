import 'package:reji_core/reji_core.dart';

enum ClaudeSetup { checking, ready, noClaude, noBridge }

class ClaudeRequest {
  const ClaudeRequest({
    required this.prompt,
    required this.folder,
    required this.canReadCode,
    required this.canEditCopy,
    this.sessionId,
  });

  final String prompt;
  final String folder;
  final bool canReadCode;
  final bool canEditCopy;

  /// Continues an earlier conversation.
  final String? sessionId;
}

sealed class ClaudeEvent {
  const ClaudeEvent();
}

class ClaudeStarted extends ClaudeEvent {
  const ClaudeStarted(this.sessionId);

  final String sessionId;
}

class ClaudeAnswered extends ClaudeEvent {
  const ClaudeAnswered(this.text);

  final String text;
}

enum ClaudeWork {
  read,
  search,
  edit,
  build,
  record,
  timeline,
  voice,
  music,
  check,
  shot,
}

/// Claude began to use a tool.
class ClaudeActed extends ClaudeEvent {
  const ClaudeActed(this.id, this.work, {this.target = '', this.code = ''});

  final String id;
  final ClaudeWork work;

  /// Name of the file or the scene, or the text searched for.
  final String target;

  /// What Claude writes into the file.
  final String code;
}

/// The tool finished and Claude is thinking about the next step.
class ClaudeActionEnded extends ClaudeEvent {
  const ClaudeActionEnded(this.id);

  final String id;
}

enum ClaudeError {
  notInstalled,
  noFolder,
  noSession,
  notLoggedIn,

  /// Claude started without the commands of Reji.
  noBridge,
  other,
}

class ClaudeFailed extends ClaudeEvent {
  const ClaudeFailed(this.error, [this.details = '']);

  final ClaudeError error;
  final String details;
}

abstract interface class IClaudeService {
  Future<ClaudeSetup> checkSetup();

  Future<Map<LocalTool, bool>> findTools();

  /// Runs one turn. Cancelling the subscription stops Claude.
  Stream<ClaudeEvent> run(ClaudeRequest request);
}

import 'dart:async';

import 'package:flutter_riverpod/misc.dart';
import 'package:reji/features/claude/repo/claude_provider.dart';
import 'package:reji/features/claude/services/i_claude_service.dart';
import 'package:reji_core/reji_core.dart';

/// Records the requests and lets a test play Claude's part.
class FakeClaude implements IClaudeService {
  final requests = <ClaudeRequest>[];
  final _events = <StreamController<ClaudeEvent>>[];
  int stopped = 0;

  Override get asOverride => claudeServiceProvider.overrideWithValue(this);

  @override
  Future<ClaudeSetup> checkSetup() async => ClaudeSetup.ready;

  @override
  Future<Map<LocalTool, bool>> findTools() async => {
    LocalTool.ffmpeg: true,
    LocalTool.flutter: false,
  };

  @override
  Stream<ClaudeEvent> run(ClaudeRequest request) {
    requests.add(request);
    final events = StreamController<ClaudeEvent>();
    events.onCancel = () {
      if (!events.isClosed) stopped++;
    };
    _events.add(events);
    return events.stream;
  }

  void emit(ClaudeEvent event) => _events.last.add(event);

  void finish() => unawaited(_events.last.close());
}

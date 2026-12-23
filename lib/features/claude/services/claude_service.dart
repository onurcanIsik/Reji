import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:reji_core/reji_core.dart';

import '../../../core/services/i_program_service.dart';
import '../../../core/utils/bridge_path.dart';
import 'i_claude_service.dart';

/// Runs the Claude Code that the user installed, without a terminal.
class ClaudeService implements IClaudeService {
  const ClaudeService(this._programs);

  final IProgramService _programs;

  static const _style =
      'The user reads your answers in a narrow panel of the Reji app. Write '
      'short plain text without markdown, and do not repeat what you saved '
      'with log_activity.';

  @override
  Future<ClaudeSetup> checkSetup() async {
    if (await _programs.find('claude') == null) return ClaudeSetup.noClaude;
    if (await _findBridge() == null) return ClaudeSetup.noBridge;
    return ClaudeSetup.ready;
  }

  /// The app brings its own bridge along. One in the PATH helps when the app
  /// runs without a complete build.
  Future<String?> _findBridge() async =>
      bundledBridge() ?? await _programs.find('reji-mcp');

  @override
  Future<Map<LocalTool, bool>> findTools() async => {
    LocalTool.simulator: await _hasSimulator(),
    LocalTool.flutter: await _programs.find('flutter') != null,
    LocalTool.ffmpeg: await _programs.find('ffmpeg') != null,
  };

  Future<bool> _hasSimulator() async {
    try {
      final result = await Process.run('xcrun', const ['--find', 'simctl']);
      return result.exitCode == 0;
    } on ProcessException {
      return false;
    }
  }

  @override
  Stream<ClaudeEvent> run(ClaudeRequest request) {
    Process? process;
    var isCancelled = false;
    final events = StreamController<ClaudeEvent>();

    Future<void> work() async {
      final claude = await _programs.find('claude');
      final bridge = await _findBridge();
      if (claude == null || bridge == null) {
        return events.add(const ClaudeFailed(ClaudeError.notInstalled));
      }
      if (!Directory(request.folder).existsSync()) {
        return events.add(const ClaudeFailed(ClaudeError.noFolder));
      }
      if (isCancelled) return;

      final started = process = await Process.start(
        claude,
        _arguments(request, bridge),
        workingDirectory: request.canReadCode
            ? request.folder
            : Directory.systemTemp.path,
        environment: {
          ...await _programs.environment,
          'MCP_TOOL_TIMEOUT': '1800000',
        },
        includeParentEnvironment: false,
      );
      if (isCancelled) {
        started.kill();
        return;
      }
      final errors = started.stderr.transform(utf8.decoder).join();
      try {
        started.stdin.write(request.prompt);
        await started.stdin.close();
      } on IOException {
        // Claude ended before reading; its output says why.
      }

      var hasResult = false;
      final lines = started.stdout
          .transform(utf8.decoder)
          .transform(const LineSplitter());
      await for (final line in lines) {
        for (final event in parse(line)) {
          if (event is ClaudeAnswered || event is ClaudeFailed) {
            hasResult = true;
          }
          events.add(event);
          // Claude would only spend the user's limit without its commands.
          if (event case ClaudeFailed(error: ClaudeError.noBridge)) {
            started.kill();
          }
        }
      }
      final details = (await errors).trim();
      if (!hasResult) events.add(failure(details));
    }

    events
      ..onListen = () async {
        try {
          await work();
        } on Exception catch (error) {
          events.add(ClaudeFailed(ClaudeError.other, '$error'));
        } finally {
          await events.close();
        }
      }
      ..onCancel = () {
        isCancelled = true;
        process?.kill();
      };
    return events.stream;
  }

  List<String> _arguments(ClaudeRequest request, String bridge) => [
    '--print',
    '--output-format=stream-json',
    '--verbose',
    // No commands, no user settings, and files only inside the copy of the app.
    '--restricted',
    '--tools=${[if (request.canReadCode) 'Read,Glob,Grep', if (request.canEditCopy) 'Edit,Write'].join(',')}',
    '--permission-mode=${request.canEditCopy ? 'acceptEdits' : 'manual'}',
    '--permission-prompts=none',
    '--allowedTools=mcp__reji',
    '--strict-mcp-config',
    '--mcp-config=${jsonEncode({
      'mcpServers': {
        'reji': {'command': bridge},
      },
    })}',
    '--append-system-prompt=$_style',
    if (request.sessionId case final id?) '--resume=$id',
  ];

  static List<ClaudeEvent> parse(String line) {
    final Object? json;
    try {
      json = jsonDecode(line);
    } on FormatException {
      return const [];
    }
    return switch (json) {
      {'type': 'system', 'subtype': 'init', 'session_id': final String id} => [
        ClaudeStarted(id),
        if (json['mcp_servers'] case [{'status': 'failed'}, ...])
          const ClaudeFailed(ClaudeError.noBridge),
      ],
      {'type': 'result', 'is_error': true} => [
        failure(
          [json['result'], ...?json['errors'] as List?].nonNulls.join('\n'),
        ),
      ],
      {'type': 'result', 'result': final String text} => [ClaudeAnswered(text)],
      {
        'type': 'assistant' || 'user',
        'message': {'content': final List<dynamic> blocks},
      } =>
        [for (final block in blocks) ?_readBlock(block)],
      _ => const [],
    };
  }

  static ClaudeEvent? _readBlock(Object? block) => switch (block) {
    {
      'type': 'tool_use',
      'id': final String id,
      'name': final String name,
      'input': final Map<String, dynamic> input,
    } =>
      _readTool(id, name.replaceFirst('mcp__reji__', ''), input),
    {'type': 'tool_result', 'tool_use_id': final String id} =>
      ClaudeActionEnded(id),
    _ => null,
  };

  static ClaudeEvent? _readTool(
    String id,
    String name,
    Map<String, dynamic> input,
  ) {
    String text(String key) => input[key] is String ? input[key] as String : '';
    return switch (name) {
      'Read' => ClaudeActed(
        id,
        ClaudeWork.read,
        target: p.basename(text('file_path')),
      ),
      'Glob' ||
      'Grep' => ClaudeActed(id, ClaudeWork.search, target: text('pattern')),
      'Edit' || 'Write' => ClaudeActed(
        id,
        ClaudeWork.edit,
        target: p.basename(text('file_path')),
        code: text(name == 'Edit' ? 'new_string' : 'content'),
      ),
      BridgeTool.buildDemo => ClaudeActed(id, ClaudeWork.build),
      BridgeTool.recordScene => ClaudeActed(
        id,
        ClaudeWork.record,
        target: text('scene'),
      ),
      BridgeTool.addClip ||
      BridgeTool.updateClip ||
      BridgeTool.removeClip ||
      BridgeTool.addTransition => ClaudeActed(id, ClaudeWork.timeline),
      BridgeTool.addNarration => ClaudeActed(id, ClaudeWork.voice),
      BridgeTool.addMusic => ClaudeActed(id, ClaudeWork.music),
      BridgeTool.checkVideo => ClaudeActed(id, ClaudeWork.check),
      BridgeTool.addShot => ClaudeActed(
        id,
        ClaudeWork.shot,
        target: text('text'),
      ),
      _ => null,
    };
  }

  static ClaudeFailed failure(String details) {
    final text = details.toLowerCase();
    if (text.contains('no conversation found')) {
      return ClaudeFailed(ClaudeError.noSession, details);
    }
    if (text.contains('/login') || text.contains('not logged in')) {
      return ClaudeFailed(ClaudeError.notLoggedIn, details);
    }
    return ClaudeFailed(ClaudeError.other, details);
  }
}

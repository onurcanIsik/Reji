import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reji_core/reji_core.dart';

import '../../../core/failure.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/services/program_service.dart';
import '../../../core/services/storage_service.dart';
import '../../edit/repo/edit_provider.dart';
import '../../export/services/render_service.dart';
import '../../production/repo/production_provider.dart';
import '../../settings/repo/settings_provider.dart';
import '../../shots/repo/shots_provider.dart';
import '../services/bridge_service.dart';
import '../services/claude_service.dart';
import '../services/i_bridge_service.dart';
import '../services/i_claude_service.dart';
import 'claude_repo.dart';
import 'claude_state.dart';
import 'studio_tools.dart';

final bridgeServiceProvider = Provider<IBridgeService>((ref) {
  final bridge = BridgeService();
  ref.onDispose(bridge.stop);
  return bridge;
});

final claudeServiceProvider = Provider<IClaudeService>(
  (ref) => ClaudeService(ref.watch(programServiceProvider)),
);

final claudeRepoProvider = Provider(
  (ref) => ClaudeRepo(
    ref.watch(storageServiceProvider),
    ref.watch(productionRepoProvider),
    ref.watch(settingsRepoProvider),
    ref.watch(recorderServiceProvider),
    ref.watch(editRepoProvider),
    StudioTools(
      edit: ref.watch(editRepoProvider),
      production: ref.watch(productionRepoProvider),
      narration: ref.watch(narrationRepoProvider),
      render: ref.watch(renderServiceProvider),
      music: ref.watch(musicServiceProvider),
      shots: ref.watch(shotsRepoProvider),
      pictures: ref.watch(shotServiceProvider),
      transitionSounds: () => ref.read(transitionSoundsProvider.future),
    ),
    onEdit: (projectId, change) async {
      final editor = editProvider(projectId);
      if (!ref.read(editor.exists)) return;
      await ref.read(editor.notifier).show(change);
    },
  ),
);

final claudeProvider = NotifierProvider<ClaudeNotifier, ClaudeState>(
  ClaudeNotifier.new,
);

class ClaudeNotifier extends Notifier<ClaudeState> {
  static const _tick = Duration(seconds: 5);
  static const _keptActions = 5;
  static const _editorOpening = Duration(milliseconds: 600);

  final _runs = <int, StreamSubscription<void>>{};
  Timer? _timer;
  DateTime? _lastCall;
  bool _isListening = false;

  ClaudeRepo get _repo => ref.read(claudeRepoProvider);

  @override
  ClaudeState build() {
    final recorder = ref.watch(recorderServiceProvider);
    ref.onDispose(() {
      _timer?.cancel();
      for (final MapEntry(key: id, value: run) in _runs.entries) {
        recorder.stop(id);
        unawaited(run.cancel());
      }
    });
    return const ClaudeState();
  }

  Future<void> start() async {
    _timer ??= Timer.periodic(_tick, (_) => _refresh());
    unawaited(_check());
    await _listen();
  }

  Future<void> _check() async {
    final service = ref.read(claudeServiceProvider);
    final (setup, tools) = await (
      service.checkSetup(),
      service.findTools(),
    ).wait;
    if (ref.mounted) state = state.copyWith(setup: setup, tools: tools);
  }

  Future<void> _listen() async {
    _isListening = await ref.read(bridgeServiceProvider).start(handle);
    if (ref.mounted) state = state.copyWith(isPortTaken: !_isListening);
  }

  void _refresh() {
    if (!_isListening) unawaited(_listen());
    if (_lastCall case final call?) {
      state = state.copyWith(
        minutesSinceCall: DateTime.now().difference(call).inMinutes,
      );
    }
  }

  /// Starts the production or continues where it stopped.
  Future<void> resume(int projectId) => _run(projectId);

  /// Claude reads the message with its next command while it is working.
  Future<void> send(int projectId, String message) async {
    final saved = await ref
        .read(productionRepoProvider)
        .log(projectId, message);
    _reload(projectId);
    await saved.fold(
      (failure) async => _setFailure(projectId, failure),
      (_) => _run(projectId),
    );
  }

  Future<void> stop(int projectId) async {
    _end(projectId);
    final paused = await ref
        .read(productionRepoProvider)
        .setPaused(projectId, true);
    paused.fold((failure) => _setFailure(projectId, failure), (_) {});
    _reload(projectId);
  }

  /// Stops and deletes the files of a project that is being deleted.
  void discard(int projectId) {
    _end(projectId);
    unawaited(ref.read(recorderServiceProvider).discard(projectId));
  }

  void stopAll() {
    for (final MapEntry(key: id, value: run) in _runs.entries) {
      ref.read(recorderServiceProvider).stop(id);
      unawaited(run.cancel());
    }
    if (_runs.isNotEmpty) unawaited(ref.read(recorderServiceProvider).rest());
    _runs.clear();
  }

  Future<void> _run(int projectId, {bool isNewSession = false}) async {
    if (state.running.contains(projectId)) return;
    state = state.copyWith(running: {...state.running, projectId});
    _setFailure(projectId, null);

    final request = await _repo.prepareRun(
      projectId,
      isNewSession: isNewSession,
    );
    // Stopped or deleted in the meantime.
    if (!ref.mounted || !state.running.contains(projectId)) return;
    _reload(projectId);
    request.fold((failure) {
      _setFailure(projectId, failure);
      _end(projectId);
    }, (request) => _follow(projectId, request));
  }

  void _follow(int projectId, ClaudeRequest request) {
    ClaudeFailed? failed;
    _runs[projectId] = ref
        .read(claudeServiceProvider)
        .run(request)
        .asyncMap((event) async {
          switch (event) {
            case ClaudeStarted(:final sessionId):
              await _repo.saveSession(projectId, sessionId);
            case ClaudeAnswered(:final text):
              if (text.trim().isEmpty) break;
              await ref
                  .read(productionRepoProvider)
                  .log(projectId, text.trim(), source: ClaudeRepo.source);
              _reload(projectId);
            case ClaudeActed():
              _addAction(projectId, event);
            case ClaudeActionEnded(:final id):
              _endAction(projectId, id);
            case ClaudeFailed():
              failed = event;
          }
        })
        .listen((_) {}, onDone: () => _finish(projectId, request, failed));
  }

  void _addAction(int projectId, ClaudeActed event) {
    final actions = state.actions[projectId] ?? const [];
    _setActions(projectId, [
      ...actions.skip(max(0, actions.length - _keptActions + 1)),
      ClaudeAction(
        id: event.id,
        work: event.work,
        target: event.target,
        code: event.code,
        startedAt: DateTime.now(),
      ),
    ]);
  }

  void _endAction(int projectId, String id) => _setActions(projectId, [
    for (final action in state.actions[projectId] ?? const <ClaudeAction>[])
      action.id == id ? action.end(DateTime.now()) : action,
  ]);

  void _setActions(int projectId, List<ClaudeAction> actions) {
    if (!ref.mounted || !state.running.contains(projectId)) return;
    state = state.copyWith(actions: {...state.actions, projectId: actions});
  }

  Future<void> _finish(
    int projectId,
    ClaudeRequest request,
    ClaudeFailed? failed,
  ) async {
    _end(projectId);
    if (!ref.mounted) return;
    if (failed == null) {
      if (await _repo.hasUnread(projectId)) await _run(projectId);
    } else if (failed.error == ClaudeError.noSession &&
        request.sessionId != null) {
      await _run(projectId, isNewSession: true);
    } else {
      _setFailure(projectId, ClaudeFailure(_explain(failed)));
      unawaited(_check());
    }
  }

  String _explain(ClaudeFailed failed) => switch (failed.error) {
    ClaudeError.notInstalled => L10n.current.productionNotInstalled,
    ClaudeError.noFolder => L10n.current.newVideoMissingFolder,
    ClaudeError.notLoggedIn => L10n.current.productionNotLoggedIn,
    ClaudeError.noBridge => L10n.current.productionNoBridge,
    _ when failed.details.isEmpty => L10n.current.productionClaudeStopped,
    _ => L10n.current.productionClaudeStoppedWith(failed.details),
  };

  void _end(int projectId) {
    state = state.copyWith(
      running: {...state.running}..remove(projectId),
      actions: {...state.actions}..remove(projectId),
    );
    ref.read(recorderServiceProvider).stop(projectId);
    if (state.running.isEmpty) {
      unawaited(ref.read(recorderServiceProvider).rest());
    }
    if (_runs.remove(projectId) case final run?) unawaited(run.cancel());
  }

  void _setFailure(int projectId, Failure? failure) {
    final failures = {...state.failures}..remove(projectId);
    if (failure != null) failures[projectId] = failure;
    state = state.copyWith(failures: failures);
  }

  void _reload(int projectId) {
    final provider = productionProvider(projectId);
    if (ref.read(provider.exists)) {
      unawaited(ref.read(provider.notifier).load());
    }
    final editor = editProvider(projectId);
    if (ref.read(editor.exists)) {
      unawaited(ref.read(editor.notifier).load());
    }
    final shots = shotsProvider(projectId);
    if (ref.read(shots.exists)) {
      unawaited(ref.read(shots.notifier).load());
    }
  }

  bool _isEdit(String tool, Map<String, dynamic> arguments) => switch (tool) {
    BridgeTool.addClip ||
    BridgeTool.updateClip ||
    BridgeTool.removeClip ||
    BridgeTool.addTransition ||
    BridgeTool.addNarration ||
    BridgeTool.addMusic => true,
    BridgeTool.setStep =>
      arguments['step'] == ProductionStage.edit.name &&
          arguments['status'] == StepStatus.active.name,
    _ => false,
  };

  /// Lets the production screen switch to the editor before the change, so
  /// that the user sees it happen.
  Future<void> _openEditor(Object? projectId) async {
    if (projectId is! int) return;
    if (ref.read(editProvider(projectId).exists)) return;
    if (!ref.read(productionProvider(projectId).exists)) return;
    state = state.copyWith(
      lastEdit: (projectId: projectId, count: (state.lastEdit?.count ?? 0) + 1),
    );
    await Future<void>.delayed(_editorOpening);
  }

  Future<(int, Object?)> handle(String path, Map<String, dynamic> body) async {
    if (path != Bridge.callPath) return (404, {'error': 'Unknown path.'});
    final tool = body['tool'];
    final arguments = body['arguments'];
    if (tool is! String || arguments is! Map<String, dynamic>) {
      return (400, {'error': 'tool or arguments is missing.'});
    }
    _lastCall = DateTime.now();
    _refresh();
    if (_isEdit(tool, arguments)) await _openEditor(arguments['project_id']);
    final result = await _repo.call(tool, arguments);
    if (arguments['project_id'] case final int id) _reload(id);
    return result.fold(
      (failure) => (422, {'error': failure.message}),
      (value) => (200, value),
    );
  }
}

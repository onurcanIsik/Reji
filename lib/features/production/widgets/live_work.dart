import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/reji_theme.dart';
import '../../../core/utils/time_format.dart';
import '../../../core/widgets/claude_pointer.dart';
import '../../claude/repo/claude_state.dart';
import '../../claude/services/i_claude_service.dart';

/// Shows what Claude is doing right now, with its pointer on the spot.
class LiveWork extends HookWidget {
  const LiveWork(this.actions, {super.key});

  /// Oldest first.
  final List<ClaudeAction> actions;

  static const _width = 380.0;
  static const _height = 600.0;
  static const _row = 30.0;
  static const _codeTop = 236.0;
  static const _codePadding = 14.0;
  static const _lineHeight = 15.0;

  /// JetBrains Mono is 0.6 em wide.
  static const _charWidth = 6.6;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.reji;
    final active = actions.where((a) => a.endedAt == null).lastOrNull;
    final edited = actions.where((a) => a.code.isNotEmpty).lastOrNull;
    final openedAt = useMemoized(DateTime.now);
    final since = active?.startedAt ?? actions.lastOrNull?.endedAt ?? openedAt;

    final typing = useAnimationController();
    useEffect(() {
      if (edited == null) return null;
      typing
        ..duration = Duration(
          milliseconds: (edited.code.length * 12).clamp(400, 6000),
        )
        ..forward(from: 0);
      return null;
    }, [edited?.id]);
    final progress = useAnimation(typing);

    final written = edited == null
        ? ''
        : edited.code.characters
              .take((edited.code.characters.length * progress).round())
              .string;
    final allLines = written.replaceAll('\t', '  ').split('\n');
    const visible = (_height - _codeTop - 44 - _codePadding) ~/ _lineHeight;
    final lines = allLines.sublist(max(0, allLines.length - visible));

    final isWriting =
        edited != null && (typing.isAnimating || active?.id == edited.id);
    final row = active == null ? actions.length : actions.indexOf(active);
    final pointer = isWriting
        ? Offset(
            min(_codePadding + lines.last.length * _charWidth, _width - 40),
            _codeTop + 30 + lines.length * _lineHeight,
          )
        : Offset(230, 34 + row * _row);

    return SizedBox(
      width: _width,
      height: _height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.panel,
                border: Border.all(color: c.line),
                borderRadius: BorderRadius.circular(RejiRadius.dialog),
              ),
            ),
          ),
          Positioned(
            left: 14,
            right: 14,
            top: 14,
            child: Column(
              children: [
                for (final action in actions)
                  _Row(
                    _icon(action.work),
                    describe(action, l10n),
                    isActive: action.endedAt == null,
                    since: action.endedAt == null ? action.startedAt : null,
                  ),
                if (active == null)
                  _Row(
                    Icons.more_horiz,
                    l10n.productionThinking,
                    isActive: true,
                    since: since,
                  ),
              ],
            ),
          ),
          if (edited != null)
            Positioned(
              left: 1,
              right: 1,
              top: _codeTop,
              bottom: 1,
              child: _Code(edited.target, lines.join('\n')),
            ),
          AnimatedPositioned(
            duration: MediaQuery.disableAnimationsOf(context) || isWriting
                ? const Duration(milliseconds: 90)
                : const Duration(milliseconds: 440),
            curve: Curves.easeOutCubic,
            left: pointer.dx,
            top: pointer.dy,
            child: IgnorePointer(
              child: ClaudePointer(isFlipped: pointer.dx > _width - 90),
            ),
          ),
        ],
      ),
    );
  }

  static IconData _icon(ClaudeWork work) => switch (work) {
    ClaudeWork.read => Icons.description_outlined,
    ClaudeWork.search => Icons.search,
    ClaudeWork.edit => Icons.edit_outlined,
    ClaudeWork.build => Icons.build_outlined,
    ClaudeWork.record => Icons.videocam_outlined,
    ClaudeWork.timeline => Icons.movie_edit,
    ClaudeWork.voice => Icons.mic_none,
    ClaudeWork.music => Icons.music_note_outlined,
    ClaudeWork.check => Icons.visibility_outlined,
    ClaudeWork.shot => Icons.image_outlined,
  };

  static String describe(ClaudeAction action, AppLocalizations l10n) {
    final ClaudeAction(:work, :target) = action;
    final isDone = action.endedAt != null;
    return switch (work) {
      ClaudeWork.read when isDone => l10n.productionHasRead(target),
      ClaudeWork.read => l10n.productionReading(target),
      ClaudeWork.search when isDone => l10n.productionSearched(target),
      ClaudeWork.search => l10n.productionSearching(target),
      ClaudeWork.edit when isDone => l10n.productionWrote(target),
      ClaudeWork.edit => l10n.productionWriting(target),
      ClaudeWork.build when isDone => l10n.productionBuilt,
      ClaudeWork.build => l10n.productionBuilding,
      ClaudeWork.record when isDone => l10n.productionRecorded(target),
      ClaudeWork.record => l10n.productionRecording(target),
      ClaudeWork.timeline => l10n.productionTimeline,
      ClaudeWork.voice => l10n.productionVoicing,
      ClaudeWork.music => l10n.productionMusic,
      ClaudeWork.check => l10n.productionChecking,
      ClaudeWork.shot => l10n.productionShot(target),
    };
  }
}

class _Row extends StatelessWidget {
  const _Row(this.icon, this.text, {required this.isActive, this.since});

  final IconData icon;
  final String text;
  final bool isActive;
  final DateTime? since;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;
    final color = isActive ? c.text : c.textMuted;

    return SizedBox(
      height: LiveWork._row,
      child: Row(
        spacing: RejiSpace.sm,
        children: [
          Icon(icon, size: 15, color: isActive ? c.accent : c.textMuted),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: RejiText.body.copyWith(color: color),
            ),
          ),
          if (since case final since?)
            _Elapsed(since)
          else
            Icon(Icons.check, size: 14, color: c.textMuted),
        ],
      ),
    );
  }
}

class _Elapsed extends HookWidget {
  const _Elapsed(this.since);

  final DateTime since;

  @override
  Widget build(BuildContext context) {
    final now = useState(DateTime.now());
    useEffect(() {
      final timer = Timer.periodic(
        const Duration(seconds: 1),
        (_) => now.value = DateTime.now(),
      );
      return timer.cancel;
    }, const []);
    final passed = now.value.difference(since);

    return Text(
      shortTime(passed.isNegative ? Duration.zero : passed),
      style: RejiText.monoSmall.copyWith(color: context.reji.textMuted),
    );
  }
}

class _Code extends StatelessWidget {
  const _Code(this.file, this.code);

  final String file;
  final String code;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        bottom: Radius.circular(RejiRadius.dialog),
      ),
      child: ColoredBox(
        color: c.field,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 30,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(
                horizontal: LiveWork._codePadding,
              ),
              decoration: BoxDecoration(
                color: c.raised,
                border: Border(top: BorderSide(color: c.line)),
              ),
              child: Text(
                file,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: RejiText.monoSmall.copyWith(color: c.textSoft),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  LiveWork._codePadding,
                  LiveWork._codePadding,
                  0,
                  0,
                ),
                child: Text(
                  code,
                  softWrap: false,
                  overflow: TextOverflow.clip,
                  textScaler: TextScaler.noScaling,
                  style: RejiText.monoSmall.copyWith(color: c.textSoft),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

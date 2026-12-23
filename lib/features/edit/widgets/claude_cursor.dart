import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/reji_theme.dart';
import '../../../core/widgets/claude_pointer.dart';
import '../../claude/repo/claude_provider.dart';
import '../repo/edit_provider.dart';

/// Claude's own mouse pointer over the editor. It follows the widget that
/// carries [spotKey].
class ClaudeCursor extends ConsumerStatefulWidget {
  const ClaudeCursor(this.projectId, {super.key, required this.spotKey});

  final int projectId;
  final GlobalKey spotKey;

  @override
  ConsumerState<ClaudeCursor> createState() => _ClaudeCursorState();
}

class _ClaudeCursorState extends ConsumerState<ClaudeCursor> {
  Offset? _position;

  void _follow() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final spot = widget.spotKey.currentContext;
    if (!mounted || spot == null) return;
    Scrollable.ensureVisible(spot, alignment: 0.5);
    // The scrolled lists move with the next frame.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _measure())
      ..scheduleFrame();
  });

  void _measure() {
    final spot = widget.spotKey.currentContext?.findRenderObject();
    final layer = mounted ? context.findRenderObject() : null;
    if (spot is! RenderBox || layer is! RenderBox) return;
    if (!spot.hasSize || !layer.hasSize) return;
    final position = layer.globalToLocal(
      spot.localToGlobal(spot.size.center(Offset.zero)),
    );
    if (position != _position) setState(() => _position = position);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(editProvider(widget.projectId).select((s) => s.cursor?.target), (
      _,
      target,
    ) {
      if (target != null) _follow();
    });
    final cursor = ref.watch(
      editProvider(widget.projectId).select((s) => s.cursor),
    );
    final isRunning = ref.watch(
      claudeProvider.select((s) => s.running.contains(widget.projectId)),
    );
    final isVisible =
        cursor != null &&
        _position != null &&
        (isRunning || cursor.action != null);

    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final position = _position ?? constraints.biggest.center(Offset.zero);
          return Stack(
            children: [
              AnimatedPositioned(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 440),
                curve: Curves.easeInOutCubic,
                left: position.dx,
                top: position.dy,
                child: AnimatedOpacity(
                  duration: RejiMotion.normal,
                  opacity: isVisible ? 1 : 0,
                  child: ClaudePointer(
                    label: cursor?.action,
                    carried: cursor?.carried,
                    isPressed: cursor?.isPressed ?? false,
                    isFlipped: position.dx > constraints.maxWidth - 220,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/reji_theme.dart';
import '../../../core/utils/time_format.dart';
import '../repo/edit_provider.dart';

class TransportBar extends ConsumerWidget {
  const TransportBar(this.projectId, {super.key});

  final int projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.reji;
    final state = ref.watch(editProvider(projectId));
    final notifier = ref.read(editProvider(projectId).notifier);

    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: c.panel,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                text: timecode(state.position),
                children: [
                  TextSpan(
                    text: ' / ${timecode(state.duration)}',
                    style: TextStyle(color: c.textMuted),
                  ),
                ],
              ),
              style: RejiText.mono,
              maxLines: 1,
            ),
          ),
          IconButton(
            tooltip: l10n.editToStart,
            onPressed: () => notifier.seek(0),
            icon: const Icon(Icons.skip_previous_outlined),
          ),
          IconButton(
            tooltip: state.isPlaying ? l10n.editPause : l10n.editPlay,
            onPressed: notifier.togglePlay,
            icon: Icon(
              state.isPlaying ? Icons.pause : Icons.play_arrow,
              size: 22,
              color: c.text,
            ),
          ),
          IconButton(
            tooltip: l10n.editToEnd,
            onPressed: () => notifier.seek(state.duration),
            icon: const Icon(Icons.skip_next_outlined),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: _SafeAreaToggle(
                value: state.showSafeArea,
                onChanged: notifier.setSafeArea,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SafeAreaToggle extends StatelessWidget {
  const _SafeAreaToggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.reji;

    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(RejiRadius.clip),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: RejiSpace.xs,
          children: [
            SizedBox.square(
              dimension: 20,
              child: Checkbox(
                value: value,
                onChanged: (value) => onChanged(value!),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                side: BorderSide(color: c.toggleOff, width: 1.5),
              ),
            ),
            Flexible(
              child: Text(
                l10n.editSafeArea,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: RejiText.body.copyWith(color: c.textSoft),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

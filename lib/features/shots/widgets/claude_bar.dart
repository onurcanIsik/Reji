import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/reji_theme.dart';
import '../../../core/widgets/status_dot.dart';
import '../../claude/repo/claude_provider.dart';
import '../../production/widgets/live_work.dart';
import '../repo/shots_provider.dart';

/// Asks Claude for a change of the store images.
class ClaudeBar extends HookWidget {
  const ClaudeBar(this.projectId, {super.key});

  final int projectId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final controller = useTextEditingController();
    final c = context.reji;

    return Container(
      padding: const EdgeInsets.all(RejiSpace.md),
      decoration: BoxDecoration(
        color: c.panel,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: Consumer(
        builder: (context, ref, _) {
          final claude = ref.watch(claudeProvider);
          final notifier = ref.read(claudeProvider.notifier);
          final isRunning = claude.running.contains(projectId);
          final work = claude.actions[projectId]
              ?.where((action) => action.endedAt == null)
              .lastOrNull;
          final failure = claude.failures[projectId];

          void send() {
            final text = controller.text.trim();
            if (text.isEmpty) return;
            final shot = ref.read(shotsProvider(projectId)).shot;
            notifier.send(
              projectId,
              shot == null ? text : l10n.shotsAbout(text, shot.id),
            );
            controller.clear();
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: RejiSpace.sm,
            children: [
              if (failure != null)
                Text(
                  failure.message,
                  style: RejiText.caption.copyWith(color: c.recording),
                ),
              Row(
                spacing: RejiSpace.sm,
                children: [
                  if (isRunning) ...[
                    StatusDot(c.working, size: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 200),
                      child: Text(
                        work == null
                            ? l10n.productionWorking
                            : LiveWork.describe(work, l10n),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RejiText.caption,
                      ),
                    ),
                  ],
                  Expanded(
                    child: TextField(
                      controller: controller,
                      style: RejiText.body,
                      onSubmitted: (_) => send(),
                      decoration: InputDecoration(
                        hintText: l10n.shotsClaudeHint,
                      ),
                    ),
                  ),
                  FilledButton(onPressed: send, child: Text(l10n.send)),
                  if (isRunning)
                    OutlinedButton(
                      onPressed: () => notifier.stop(projectId),
                      child: Text(l10n.productionStop),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

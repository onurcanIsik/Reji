import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/constants/production_strings.dart';
import '../../../core/constants/shot_strings.dart';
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
              shot == null ? text : ShotStrings.about(text, shot.id),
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
                            ? ProductionStrings.working
                            : LiveWork.describe(work),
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
                      decoration: const InputDecoration(
                        hintText: ShotStrings.claudeHint,
                      ),
                    ),
                  ),
                  FilledButton(
                    onPressed: send,
                    child: const Text(AppStrings.send),
                  ),
                  if (isRunning)
                    OutlinedButton(
                      onPressed: () => notifier.stop(projectId),
                      child: const Text(ProductionStrings.stop),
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

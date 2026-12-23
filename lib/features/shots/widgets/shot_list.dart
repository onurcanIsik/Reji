import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/reji_theme.dart';
import '../repo/shots_provider.dart';
import 'shot_pictures.dart';

class ShotList extends ConsumerWidget {
  const ShotList(this.projectId, {super.key});

  final int projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.reji;
    final provider = shotsProvider(projectId);
    final notifier = ref.read(provider.notifier);
    final service = ref.watch(shotServiceProvider);
    final state = ref.watch(provider);
    final selected = state.shot;
    final index = selected == null ? -1 : state.shots.indexOf(selected);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          child: OutlinedButton.icon(
            onPressed: state.isLoaded ? notifier.add : null,
            icon: const Icon(Icons.add),
            label: Text(l10n.shotsAdd),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
            itemCount: state.shots.length,
            itemBuilder: (context, i) {
              final shot = state.shots[i];
              final isSelected = shot.id == selected?.id;
              return Padding(
                key: ValueKey(shot.id),
                padding: const EdgeInsets.only(bottom: RejiSpace.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: RejiSpace.sm,
                  children: [
                    SizedBox(
                      width: 18,
                      child: Text(
                        '${i + 1}',
                        style: RejiText.monoSmall.copyWith(
                          color: isSelected ? c.accent : c.textMuted,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: isSelected,
                        label: '${l10n.shotsImage} ${i + 1}',
                        child: GestureDetector(
                          onTap: () => notifier.select(shot.id),
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              border: Border.all(
                                width: 2,
                                color: isSelected ? c.accent : c.line,
                              ),
                              borderRadius: BorderRadius.circular(
                                RejiRadius.box,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(
                                RejiRadius.clip,
                              ),
                              child: ShotPicture(
                                service: service,
                                projectId: projectId,
                                shot: shot,
                                size: state.size,
                                media: state.media,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        if (selected != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: c.line)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  tooltip: l10n.shotsMoveLeft,
                  onPressed: index > 0 ? () => notifier.move(-1) : null,
                  icon: const Icon(Icons.arrow_upward),
                ),
                IconButton(
                  tooltip: l10n.shotsMoveRight,
                  onPressed: index < state.shots.length - 1
                      ? () => notifier.move(1)
                      : null,
                  icon: const Icon(Icons.arrow_downward),
                ),
                IconButton(
                  tooltip: l10n.shotsDuplicate,
                  onPressed: notifier.duplicate,
                  icon: const Icon(Icons.copy_outlined),
                ),
                if (state.isBilingual)
                  IconButton(
                    tooltip: l10n.shotsCopyLanguage,
                    onPressed: notifier.copyToOtherLanguage,
                    icon: const Icon(Icons.translate),
                  ),
                IconButton(
                  tooltip: l10n.delete,
                  onPressed: notifier.delete,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

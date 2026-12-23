import 'package:flutter/material.dart';
import 'package:reji_core/reji_core.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/labels.dart';
import '../../../core/models/production_step.dart';
import '../../../core/theme/reji_theme.dart';

class StepList extends StatelessWidget {
  const StepList(this.steps, {super.key});

  final List<ProductionStep> steps;

  @override
  Widget build(BuildContext context) => ListView.separated(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
    itemCount: steps.length,
    separatorBuilder: (_, _) => const SizedBox(height: 2),
    itemBuilder: (_, index) => _StepRow(steps[index]),
  );
}

class _StepRow extends StatelessWidget {
  const _StepRow(this.step);

  final ProductionStep step;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;
    final color = step.status == StepStatus.pending ? c.stepPending : c.accent;

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: step.status == StepStatus.active ? c.selected : null,
        borderRadius: BorderRadius.circular(RejiRadius.control),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 11,
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: step.status == StepStatus.done ? color : null,
                  border: Border.all(color: color, width: 2),
                ),
              ),
              Expanded(
                child: Text(
                  step.stage.label(context.l10n),
                  style: RejiText.bodyStrong,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(left: 27),
            child: Text(
              step.detail ?? context.l10n.productionWaiting,
              style: RejiText.caption.copyWith(color: c.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

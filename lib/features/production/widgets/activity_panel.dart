import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../core/constants/app_names.dart';
import '../../../core/failure.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/models/production_step.dart';
import '../../../core/theme/reji_theme.dart';

class ActivityPanel extends HookWidget {
  const ActivityPanel({
    super.key,
    required this.activity,
    this.failure,
    required this.onSend,
  });

  final List<ActivityEntry> activity;
  final Failure? failure;
  final ValueChanged<String> onSend;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.reji;
    final controller = useTextEditingController();
    final scroll = useScrollController();
    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scroll.hasClients) scroll.jumpTo(scroll.position.maxScrollExtent);
      });
      return null;
    }, [activity.length]);

    void send() {
      final text = controller.text.trim();
      if (text.isEmpty) return;
      onSend(text);
      controller.clear();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 6),
          child: Text(
            AppNames.claude,
            style: RejiText.bodyStrong.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        if (failure case final failure?)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Text(
              failure.message,
              style: RejiText.body.copyWith(color: c.recording),
            ),
          ),
        Expanded(
          child: SingleChildScrollView(
            controller: scroll,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (final entry in activity) _ActivityRow(entry)],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: c.line)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 9,
            children: [
              SizedBox(
                height: 62,
                child: TextField(
                  controller: controller,
                  style: RejiText.body,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  decoration: InputDecoration(
                    hintText: l10n.productionMessageHint,
                    contentPadding: const EdgeInsets.all(10),
                  ),
                ),
              ),
              OutlinedButton(onPressed: send, child: Text(l10n.send)),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow(this.entry);

  final ActivityEntry entry;

  @override
  Widget build(BuildContext context) {
    final muted = RejiText.monoSmall.copyWith(color: context.reji.textMuted);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          SizedBox(width: 48, child: Text(entry.time, style: muted)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(entry.message, style: RejiText.body),
                Text(entry.source ?? context.l10n.productionYou, style: muted),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

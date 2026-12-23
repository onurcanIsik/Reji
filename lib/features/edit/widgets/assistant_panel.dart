import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/constants/edit_strings.dart';
import '../../../core/constants/production_strings.dart';
import '../../../core/failure.dart';
import '../../../core/models/production_step.dart';
import '../../../core/models/timeline.dart';
import '../../../core/theme/reji_theme.dart';
import '../../../core/widgets/reji_segments.dart';
import '../../../core/widgets/status_dot.dart';
import 'track_color.dart';

enum _Tab {
  claude(AppStrings.claude),
  details(EditStrings.details);

  const _Tab(this.label);

  final String label;
}

class AssistantPanel extends HookWidget {
  const AssistantPanel({
    super.key,
    required this.selected,
    required this.activity,
    this.failure,
    required this.isRunning,
    this.action,
    required this.onStop,
    required this.onSend,
    required this.details,
  });

  final TimelineClip? selected;
  final List<ActivityEntry> activity;
  final Failure? failure;
  final bool isRunning;

  /// What Claude is doing on the timeline.
  final String? action;
  final VoidCallback onStop;
  final ValueChanged<String> onSend;

  /// Shown in the tab next to Claude.
  final Widget details;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;
    final tab = useState(_Tab.claude);
    final controller = useTextEditingController();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 54,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.line)),
          ),
          child: RejiSegments(
            options: {for (final t in _Tab.values) t: t.label},
            selected: tab.value,
            onSelected: (value) => tab.value = value,
          ),
        ),
        ...switch (tab.value) {
          _Tab.claude => [
            Expanded(child: _Conversation(activity, failure: failure)),
            if (isRunning) _Working(action, onStop: onStop),
            _Composer(
              controller: controller,
              selected: selected,
              onSend: onSend,
            ),
          ],
          _Tab.details => [Expanded(child: details)],
        },
      ],
    );
  }
}

class _Conversation extends HookWidget {
  const _Conversation(this.activity, {this.failure});

  final List<ActivityEntry> activity;
  final Failure? failure;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;
    final scroll = useScrollController();
    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scroll.hasClients) scroll.jumpTo(scroll.position.maxScrollExtent);
      });
      return null;
    }, [activity.length, failure]);

    return SingleChildScrollView(
      controller: scroll,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: RejiSpace.md,
        children: [
          if (activity.isEmpty)
            Text(
              EditStrings.noConversation,
              style: RejiText.body.copyWith(color: c.textMuted),
            ),
          for (final entry in activity)
            if (entry.source == ProductionStrings.you)
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  margin: const EdgeInsets.only(left: 40),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: c.selected,
                    borderRadius: BorderRadius.circular(RejiRadius.box),
                  ),
                  child: SelectableText(entry.message, style: RejiText.body),
                ),
              )
            else
              SelectableText(
                entry.message,
                style: RejiText.body.copyWith(color: c.textSoft),
              ),
          if (failure case final failure?)
            Text(
              failure.message,
              style: RejiText.body.copyWith(color: c.recording),
            ),
        ],
      ),
    );
  }
}

class _Working extends StatelessWidget {
  const _Working(this.action, {required this.onStop});

  final String? action;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
    child: Row(
      spacing: RejiSpace.sm,
      children: [
        StatusDot(context.reji.working, size: 8),
        Expanded(
          child: Text(
            action ?? ProductionStrings.working,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: RejiText.body,
          ),
        ),
        OutlinedButton(
          onPressed: onStop,
          child: const Text(ProductionStrings.stop),
        ),
      ],
    ),
  );
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.selected,
    required this.onSend,
  });

  static const _suggestions = [
    EditStrings.shortenHook,
    EditStrings.shortenVideo,
    EditStrings.lowerMusic,
  ];

  final TextEditingController controller;
  final TimelineClip? selected;
  final ValueChanged<String> onSend;

  void _send() {
    final text = controller.text.trim();
    if (text.isEmpty) return;
    onSend(text);
    controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.reji;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 9,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final suggestion in _suggestions)
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: c.textSoft,
                    minimumSize: const Size(0, RejiSize.controlCompact),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    textStyle: RejiText.caption,
                  ),
                  onPressed: () => controller.text = suggestion,
                  child: Text(suggestion),
                ),
            ],
          ),
          Container(
            height: 120,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: c.field,
              border: Border.all(color: c.lineField),
              borderRadius: BorderRadius.circular(RejiRadius.control),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (selected case final clip?)
                  Padding(
                    padding: const EdgeInsets.only(bottom: RejiSpace.xs),
                    child: Row(
                      spacing: 7,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          color: clip.track.color(c),
                        ),
                        Expanded(
                          child: Text(
                            EditStrings.selected(clip.title),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: RejiText.caption.copyWith(color: c.textSoft),
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: TextField(
                    controller: controller,
                    style: RejiText.body,
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                    decoration: const InputDecoration(
                      hintText: EditStrings.messageHint,
                      filled: false,
                      contentPadding: EdgeInsets.zero,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    onPressed: _send,
                    child: const Text(AppStrings.send),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

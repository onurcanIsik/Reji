import 'package:flutter/material.dart';

import '../theme/reji_theme.dart';
import 'status_dot.dart';

class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.title, required this.rows});

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;

    return Padding(
      padding: const EdgeInsets.only(bottom: RejiSpace.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: RejiSpace.lg,
        children: [
          Text(title, style: RejiText.section),
          Container(
            decoration: BoxDecoration(
              color: c.panel,
              border: Border.all(color: c.line),
              borderRadius: BorderRadius.circular(RejiRadius.box),
            ),
            child: Column(
              children: [
                for (final (index, row) in rows.indexed) ...[
                  if (index > 0) Divider(height: 1, color: c.line),
                  row,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.title,
    this.subtitle,
    this.titleStyle = RejiText.bodyStrong,
    required this.trailing,
  });

  final String title;
  final String? subtitle;
  final TextStyle titleStyle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: subtitle == null ? 54 : 58),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          spacing: RejiSpace.lg,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: titleStyle),
                  if (subtitle case final subtitle?)
                    Text(
                      subtitle,
                      style: RejiText.caption.copyWith(
                        color: context.reji.textMuted,
                      ),
                    ),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}

class StatusLabel extends StatelessWidget {
  const StatusLabel(this.text, {super.key, this.active = true});

  final String text;
  final bool active;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: RejiSpace.sm,
    children: [
      StatusDot(active ? context.reji.accent : context.reji.idle),
      Text(text, style: RejiText.body),
    ],
  );
}

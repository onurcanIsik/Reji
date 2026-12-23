import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme/reji_theme.dart';

class EditorBar extends StatelessWidget {
  const EditorBar({
    super.key,
    required this.title,
    required this.subtitle,
    this.actions = const [],
  });

  final String title;
  final String subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.reji;

    return Container(
      height: RejiSize.editorBar,
      padding: const EdgeInsets.symmetric(horizontal: RejiSpace.md),
      decoration: BoxDecoration(
        color: c.panel,
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      child: Row(
        spacing: RejiSpace.sm,
        children: [
          IconButton(
            tooltip: l10n.back,
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back_ios_new, size: 13),
          ),
          Expanded(
            child: Text.rich(
              TextSpan(
                text: title,
                style: RejiText.bodyStrong.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                children: [
                  TextSpan(
                    text: '   $subtitle',
                    style: RejiText.body.copyWith(color: c.textMuted),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

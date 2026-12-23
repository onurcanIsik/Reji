import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme/reji_theme.dart';

Future<T?> showRejiDialog<T>(BuildContext context, Widget dialog) => showDialog(
  context: context,
  barrierColor: context.reji.scrim.withValues(alpha: 0.85),
  builder: (_) => dialog,
);

class RejiDialog extends StatelessWidget {
  const RejiDialog({
    super.key,
    required this.title,
    required this.width,
    required this.note,
    required this.actions,
    required this.child,
  });

  final String title;
  final double width;

  /// Shown on the left of the footer.
  final String note;
  final List<Widget> actions;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.reji;
    final line = BorderSide(color: c.line);

    return Dialog(
      backgroundColor: c.panel,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(RejiRadius.dialog),
        side: BorderSide(color: c.lineControl),
      ),
      child: SizedBox(
        width: width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 53,
              padding: const EdgeInsets.only(left: 20, right: 11),
              decoration: BoxDecoration(border: Border(bottom: line)),
              child: Row(
                children: [
                  Expanded(child: Text(title, style: RejiText.section)),
                  IconButton(
                    tooltip: l10n.close,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: child,
              ),
            ),
            Container(
              height: 61,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(border: Border(top: line)),
              child: Row(
                spacing: RejiSpace.sm,
                children: [
                  Expanded(
                    child: Text(
                      note,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: RejiText.caption.copyWith(color: c.textMuted),
                    ),
                  ),
                  ...actions,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

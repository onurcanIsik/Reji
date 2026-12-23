import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../theme/reji_theme.dart';
import 'reji_dialog.dart';

/// Right click opens a menu that deletes the child after a confirmation.
class DeleteMenu extends StatelessWidget {
  const DeleteMenu({
    super.key,
    required this.name,
    required this.note,
    required this.onDelete,
    required this.child,
  });

  final String name;
  final String note;
  final VoidCallback onDelete;
  final Widget child;

  Future<void> _open(BuildContext context, Offset position) async {
    final c = context.reji;
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final chosen = await showMenu<bool>(
      context: context,
      color: c.raised,
      position: RelativeRect.fromRect(
        overlay.globalToLocal(position) & Size.zero,
        Offset.zero & overlay.size,
      ),
      items: const [
        PopupMenuItem(
          value: true,
          height: RejiSize.control,
          child: Text(AppStrings.delete, style: RejiText.body),
        ),
      ],
    );
    if (chosen != true || !context.mounted) return;
    final confirmed = await showRejiDialog<bool>(
      context,
      _ConfirmDialog(name: name, note: note),
    );
    if (confirmed == true) onDelete();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onSecondaryTapUp: (details) => _open(context, details.globalPosition),
    child: child,
  );
}

class _ConfirmDialog extends StatelessWidget {
  const _ConfirmDialog({required this.name, required this.note});

  final String name;
  final String note;

  @override
  Widget build(BuildContext context) => RejiDialog(
    title: AppStrings.deleteTitle(name),
    width: 460,
    note: AppStrings.cannotUndo,
    actions: [
      OutlinedButton(
        onPressed: () => Navigator.pop(context),
        child: const Text(AppStrings.cancel),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, true),
        child: const Text(AppStrings.delete),
      ),
    ],
    child: Text(note, style: RejiText.body),
  );
}

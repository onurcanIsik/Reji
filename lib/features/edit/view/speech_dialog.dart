import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/reji_theme.dart';
import '../../../core/widgets/reji_dialog.dart';

/// Returns the text to read aloud.
class SpeechDialog extends HookWidget {
  const SpeechDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final controller = useTextEditingController();
    useListenable(controller);

    return RejiDialog(
      title: l10n.editSpeechTitle,
      width: 480,
      note: l10n.editSpeechNote,
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: controller.text.trim().isEmpty
              ? null
              : () => Navigator.pop(context, controller.text.trim()),
          child: Text(l10n.editAddSpeech),
        ),
      ],
      child: TextField(
        controller: controller,
        autofocus: true,
        minLines: 4,
        maxLines: 8,
        maxLength: 400,
        style: RejiText.body,
        decoration: InputDecoration(
          hintText: l10n.editSpeechHint,
          counterText: '',
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/constants/edit_strings.dart';
import '../../../core/theme/reji_theme.dart';
import '../../../core/widgets/reji_dialog.dart';

/// Returns the text to read aloud.
class SpeechDialog extends HookWidget {
  const SpeechDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = useTextEditingController();
    useListenable(controller);

    return RejiDialog(
      title: EditStrings.speechTitle,
      width: 480,
      note: EditStrings.speechNote,
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(AppStrings.cancel),
        ),
        FilledButton(
          onPressed: controller.text.trim().isEmpty
              ? null
              : () => Navigator.pop(context, controller.text.trim()),
          child: const Text(EditStrings.addSpeech),
        ),
      ],
      child: TextField(
        controller: controller,
        autofocus: true,
        minLines: 4,
        maxLines: 8,
        maxLength: 400,
        style: RejiText.body,
        decoration: const InputDecoration(
          hintText: EditStrings.speechHint,
          counterText: '',
        ),
      ),
    );
  }
}

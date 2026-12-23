import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../constants/app_strings.dart';

class CopyButton extends HookWidget {
  const CopyButton(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final copied = useState(false);

    return OutlinedButton(
      onPressed: () async {
        await Clipboard.setData(ClipboardData(text: text));
        if (context.mounted) copied.value = true;
      },
      child: Text(copied.value ? AppStrings.copied : AppStrings.copy),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../l10n/l10n.dart';

class CopyButton extends HookWidget {
  const CopyButton(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final copied = useState(false);

    return OutlinedButton(
      onPressed: () async {
        await Clipboard.setData(ClipboardData(text: text));
        if (context.mounted) copied.value = true;
      },
      child: Text(copied.value ? l10n.copied : l10n.copy),
    );
  }
}

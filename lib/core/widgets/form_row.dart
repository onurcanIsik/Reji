import 'package:flutter/material.dart';

import '../theme/reji_theme.dart';

class FormLabel extends StatelessWidget {
  const FormLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: RejiText.body.copyWith(color: context.reji.textLabel));
}

class FormRow extends StatelessWidget {
  const FormRow({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(width: 108, child: FormLabel(label)),
      Expanded(
        child: Align(alignment: Alignment.centerLeft, child: child),
      ),
    ],
  );
}

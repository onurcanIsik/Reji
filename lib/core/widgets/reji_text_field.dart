import 'package:flutter/material.dart';

import '../theme/reji_theme.dart';

class RejiTextField extends StatelessWidget {
  const RejiTextField({
    super.key,
    this.width,
    this.hint,
    required this.initialValue,
    required this.onChanged,
  });

  final double? width;
  final String? hint;
  final String initialValue;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: RejiSize.control,
    child: TextFormField(
      initialValue: initialValue,
      onChanged: onChanged,
      style: RejiText.body,
      textAlignVertical: TextAlignVertical.center,
      decoration: InputDecoration(
        hintText: hint,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        visualDensity: VisualDensity.standard,
      ),
    ),
  );
}

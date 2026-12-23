import 'package:flutter/material.dart';

/// Material's switch, scaled down to desktop size.
class RejiSwitch extends StatelessWidget {
  const RejiSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 40,
    height: 25,
    child: OverflowBox(
      maxWidth: double.infinity,
      maxHeight: double.infinity,
      child: Transform.scale(
        scale: 40 / 52,
        child: Semantics(
          label: label,
          child: Switch(value: value, onChanged: onChanged),
        ),
      ),
    ),
  );
}

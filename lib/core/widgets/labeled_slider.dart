import 'package:flutter/material.dart';

import '../theme/reji_theme.dart';
import 'form_row.dart';

class LabeledSlider extends StatelessWidget {
  const LabeledSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.format,
    this.onStart,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final String Function(double value) format;

  /// Called once before a drag.
  final VoidCallback? onStart;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: RejiSize.controlCompact,
    child: Row(
      children: [
        SizedBox(width: 108, child: FormLabel(label)),
        Expanded(
          child: SliderTheme(
            data: SliderThemeData(
              trackHeight: 3,
              overlayShape: SliderComponentShape.noOverlay,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              inactiveTrackColor: context.reji.line,
              thumbColor: context.reji.text,
            ),
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              label: label,
              semanticFormatterCallback: format,
              onChangeStart: (_) => onStart?.call(),
              onChanged: onChanged,
            ),
          ),
        ),
        SizedBox(
          width: 46,
          child: Text(
            format(value),
            textAlign: TextAlign.end,
            style: RejiText.monoSmall.copyWith(color: context.reji.textMuted),
          ),
        ),
      ],
    ),
  );
}

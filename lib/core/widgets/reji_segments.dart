import 'package:flutter/material.dart';

import '../theme/reji_theme.dart';

class RejiSegments<T> extends StatelessWidget {
  const RejiSegments({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;

    return Container(
      height: RejiSize.control,
      padding: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: c.field,
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(RejiRadius.control),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final MapEntry(:key, :value) in options.entries)
            _Segment(
              label: value,
              selected: key == selected,
              onTap: () => onSelected(key),
            ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;
    final radius = BorderRadius.circular(RejiRadius.clip);

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? c.segment : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: RejiSpace.md),
            child: Center(
              child: Text(
                label,
                style: RejiText.caption.copyWith(
                  color: selected ? c.text : c.textSoft,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../theme/reji_theme.dart';

class RejiSelect<T> extends StatelessWidget {
  const RejiSelect({
    super.key,
    this.width,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final double? width;
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;

    return Container(
      width: width,
      height: RejiSize.control,
      padding: const EdgeInsets.only(left: 14, right: 6),
      decoration: BoxDecoration(
        color: c.field,
        border: Border.all(color: c.lineField),
        borderRadius: BorderRadius.circular(RejiRadius.control),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: selected,
          isExpanded: true,
          isDense: true,
          itemHeight: null,
          style: RejiText.body.copyWith(color: c.text),
          dropdownColor: c.raised,
          borderRadius: BorderRadius.circular(RejiRadius.control),
          icon: Icon(Icons.keyboard_arrow_down, color: c.textSoft),
          iconSize: RejiSize.icon,
          onChanged: (value) => onSelected(value as T),
          items: [
            for (final MapEntry(:key, :value) in options.entries)
              DropdownMenuItem(
                value: key,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
          ],
          selectedItemBuilder: (_) => [
            for (final label in options.values)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

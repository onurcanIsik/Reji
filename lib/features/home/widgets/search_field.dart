import 'package:flutter/material.dart';

import '../../../core/constants/home_strings.dart';
import '../../../core/theme/reji_theme.dart';

class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    this.initialValue = '',
    required this.onChanged,
  });

  final String initialValue;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      height: RejiSize.control,
      child: TextFormField(
        initialValue: initialValue,
        onChanged: onChanged,
        style: RejiText.body,
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          hintText: HomeStrings.search,
          contentPadding: EdgeInsets.zero,
          prefixIcon: Icon(
            Icons.search,
            size: RejiSize.icon,
            color: context.reji.textMuted,
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 32,
            minHeight: RejiSize.control,
          ),
        ),
      ),
    );
  }
}

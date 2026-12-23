import 'package:flutter/material.dart';

import '../theme/reji_theme.dart';

class ScreenBar extends StatelessWidget {
  const ScreenBar({
    super.key,
    required this.title,
    this.filter,
    this.actions = const [],
  });

  final String title;

  /// Scrolls sideways when it does not fit.
  final Widget? filter;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: RejiSize.screenBar,
      padding: const EdgeInsets.symmetric(horizontal: RejiSpace.xxl),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.reji.line)),
      ),
      child: Row(
        spacing: RejiSpace.md,
        children: [
          Text(title, style: RejiText.heading),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: filter,
              ),
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../theme/reji_theme.dart';

Route<T> rejiRoute<T>(Widget page) => PageRouteBuilder<T>(
  transitionDuration: RejiMotion.normal,
  reverseTransitionDuration: RejiMotion.fast,
  pageBuilder: (_, _, _) => page,
  transitionsBuilder: (_, animation, _, child) => FadeTransition(
    opacity: animation.drive(CurveTween(curve: RejiMotion.curve)),
    child: child,
  ),
);

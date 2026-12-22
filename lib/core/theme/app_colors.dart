import 'package:flutter/material.dart';

import '../brand/reji_colors.dart';

class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.primary,
    required this.onPrimary,
    required this.success,
    required this.warning,
    required this.danger,
    required this.onDanger,
    required this.videoTrack,
    required this.textTrack,
    required this.transitionTrack,
    required this.onTrack,
  });

  static const dark = AppColors(
    background: RejiColors.navy,
    surface: Color(0xFF182B38),
    surfaceAlt: Color(0xFF223847),
    border: Color(0xFF34495A),
    textPrimary: RejiColors.cream,
    textSecondary: Color(0xFFA9B7C0),
    primary: RejiColors.teal,
    onPrimary: RejiColors.navy,
    success: Color(0xFF6FCF97),
    warning: RejiColors.amber,
    danger: Color(0xFFFF8A8A),
    onDanger: RejiColors.navy,
    videoTrack: RejiColors.teal,
    textTrack: RejiColors.amber,
    transitionTrack: RejiColors.coral,
    onTrack: RejiColors.navy,
  );

  static const light = AppColors(
    background: RejiColors.cream,
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFEBE6DD),
    border: Color(0xFFD5CEC2),
    textPrimary: RejiColors.navy,
    textSecondary: Color(0xFF4F5F6A),
    primary: Color(0xFF0B6B63),
    onPrimary: Color(0xFFFFFFFF),
    success: Color(0xFF1F6B3F),
    warning: Color(0xFF805000),
    danger: Color(0xFFB3261E),
    onDanger: Color(0xFFFFFFFF),
    videoTrack: RejiColors.teal,
    textTrack: RejiColors.amber,
    transitionTrack: RejiColors.coral,
    onTrack: RejiColors.navy,
  );

  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color primary;
  final Color onPrimary;
  final Color success;
  final Color warning;
  final Color danger;
  final Color onDanger;
  final Color videoTrack;
  final Color textTrack;
  final Color transitionTrack;
  final Color onTrack;

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceAlt,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? primary,
    Color? onPrimary,
    Color? success,
    Color? warning,
    Color? danger,
    Color? onDanger,
    Color? videoTrack,
    Color? textTrack,
    Color? transitionTrack,
    Color? onTrack,
  }) => AppColors(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    surfaceAlt: surfaceAlt ?? this.surfaceAlt,
    border: border ?? this.border,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    primary: primary ?? this.primary,
    onPrimary: onPrimary ?? this.onPrimary,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
    onDanger: onDanger ?? this.onDanger,
    videoTrack: videoTrack ?? this.videoTrack,
    textTrack: textTrack ?? this.textTrack,
    transitionTrack: transitionTrack ?? this.transitionTrack,
    onTrack: onTrack ?? this.onTrack,
  );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      onDanger: Color.lerp(onDanger, other.onDanger, t)!,
      videoTrack: Color.lerp(videoTrack, other.videoTrack, t)!,
      textTrack: Color.lerp(textTrack, other.textTrack, t)!,
      transitionTrack: Color.lerp(transitionTrack, other.transitionTrack, t)!,
      onTrack: Color.lerp(onTrack, other.onTrack, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}

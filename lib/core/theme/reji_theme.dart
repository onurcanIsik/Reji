import 'package:flutter/material.dart';

/// Boşluklar.
abstract final class RejiSpace {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
}

/// Köşeler.
abstract final class RejiRadius {
  static const double clip = 4;
  static const double control = 6;
  static const double box = 8;
  static const double dialog = 10;
}

/// Sabit ölçüler.
abstract final class RejiSize {
  static const double control = 32;
  static const double controlCompact = 28;
  static const double icon = 16;
  static const double navRow = 34;
  static const double sidebar = 200;
  static const double screenBar = 56;
  static const double editorBar = 48;
  static const double mediaPanel = 236;
  static const double sidePanel = 312;
  static const double trackHeader = 128;
  static const double ruler = 26;
  static const double trackVideo = 52;
  static const double trackMusic = 46;
  static const double track = 38;
  static const Size minWindow = Size(1180, 760);
  static const Size minContent = Size(1180, 728);
}

/// Hareket süreleri.
abstract final class RejiMotion {
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration normal = Duration(milliseconds: 180);
  static const Curve curve = Curves.easeOut;
}

/// Reji renkleri. Uygulama tek temalı olduğu için değerler sabittir.
@immutable
class RejiColors extends ThemeExtension<RejiColors> {
  const RejiColors();

  // Yüzeyler
  Color get scrim => const Color(0xFF0B0C0E);
  Color get canvas => const Color(0xFF0F1113);
  Color get field => const Color(0xFF121416);
  Color get window => const Color(0xFF17191C);
  Color get panel => const Color(0xFF1E2124);
  Color get raised => const Color(0xFF2A2E32);
  Color get selected => const Color(0xFF30353A);
  Color get segment => const Color(0xFF3A4046);

  // Çizgiler
  Color get lineSoft => const Color(0xFF26292D);
  Color get line => const Color(0xFF33383D);
  Color get lineControl => const Color(0xFF3D4349);
  Color get lineField => const Color(0xFF454C52);

  // Yazı
  Color get text => const Color(0xFFECEEEF);
  Color get textSoft => const Color(0xFFC6CCD0);
  Color get textLabel => const Color(0xFFB9C0C5);
  Color get textMuted => const Color(0xFFA0A8AE);

  // Vurgu ve durum
  Color get accent => const Color(0xFF2EC4B6);
  Color get onAccent => const Color(0xFF0B1F1D);
  Color get toggleOn => const Color(0xFF1F9187);
  Color get toggleOff => const Color(0xFF565E65);
  Color get recording => const Color(0xFFFF6B4A);
  Color get working => const Color(0xFFE8A33A);
  Color get idle => const Color(0xFF7C858C);
  Color get stepPending => const Color(0xFF5B646B);

  // Klipler
  Color get clipVideo => const Color(0xFF28706A);
  Color get clipText => const Color(0xFF86631F);
  Color get clipTransition => const Color(0xFF9C4F3B);
  Color get clipNarration => const Color(0xFF5A4E80);
  Color get clipMusic => const Color(0xFF3C5563);
  Color get onClip => const Color(0xFFFFFFFF);
  Color get waveform => const Color(0xFFA9C6D5);

  @override
  RejiColors copyWith() => this;

  @override
  RejiColors lerp(covariant RejiColors? other, double t) => this;
}

/// Yazı stilleri. Renk verilmezse temanın ana metin rengi kullanılır.
abstract final class RejiText {
  static const String sans = 'Inter';
  static const String monoFamily = 'JetBrains Mono';

  static const TextStyle title = TextStyle(
    fontFamily: sans,
    fontSize: 20,
    height: 25 / 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
  );
  static const TextStyle heading = TextStyle(
    fontFamily: sans,
    fontSize: 17,
    height: 22 / 17,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.17,
  );
  static const TextStyle section = TextStyle(
    fontFamily: sans,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );
  static const TextStyle body = TextStyle(
    fontFamily: sans,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
  static const TextStyle bodyStrong = TextStyle(
    fontFamily: sans,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
  );
  static const TextStyle caption = TextStyle(
    fontFamily: sans,
    fontSize: 12,
    height: 17 / 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
  static const TextStyle mono = TextStyle(
    fontFamily: monoFamily,
    fontSize: 12,
    height: 17 / 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
  static const TextStyle monoSmall = TextStyle(
    fontFamily: monoFamily,
    fontSize: 11,
    height: 15 / 11,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
  );
}

extension RejiThemeContext on BuildContext {
  RejiColors get reji => Theme.of(this).extension<RejiColors>()!;
}

ThemeData buildRejiTheme() {
  const c = RejiColors();

  final controlShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(RejiRadius.control),
  );

  OutlineInputBorder fieldBorder(Color color, double width) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(RejiRadius.control),
        borderSide: BorderSide(color: color, width: width),
      );

  WidgetStateProperty<BorderSide?> focusSide(BorderSide? normal) =>
      WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.focused)
            ? BorderSide(color: c.accent, width: 2)
            : normal,
      );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: RejiText.sans,
    visualDensity: VisualDensity.compact,
    splashFactory: NoSplash.splashFactory,
    scaffoldBackgroundColor: c.window,
    canvasColor: c.panel,
    dividerColor: c.line,
    hoverColor: const Color(0x0FFFFFFF),
    highlightColor: Colors.transparent,
    colorScheme: ColorScheme.dark(
      primary: c.accent,
      onPrimary: c.onAccent,
      secondary: c.raised,
      onSecondary: c.text,
      surface: c.panel,
      onSurface: c.text,
      onSurfaceVariant: c.textMuted,
      outline: c.lineControl,
      outlineVariant: c.line,
      scrim: c.scrim,
    ),
    textTheme: const TextTheme(
      titleLarge: RejiText.title,
      titleMedium: RejiText.heading,
      titleSmall: RejiText.section,
      bodyLarge: RejiText.body,
      bodyMedium: RejiText.body,
      bodySmall: RejiText.caption,
      labelLarge: RejiText.bodyStrong,
    ).apply(bodyColor: c.text, displayColor: c.text),
    iconTheme: IconThemeData(size: RejiSize.icon, color: c.textSoft),
    filledButtonTheme: FilledButtonThemeData(
      style:
          FilledButton.styleFrom(
            backgroundColor: c.accent,
            foregroundColor: c.onAccent,
            minimumSize: const Size(0, RejiSize.control),
            padding: const EdgeInsets.symmetric(horizontal: 13),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.standard,
            textStyle: RejiText.bodyStrong,
            shape: controlShape,
          ).copyWith(
            side: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.focused)
                  ? BorderSide(color: c.text, width: 2)
                  : null,
            ),
          ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: c.raised,
        foregroundColor: c.text,
        minimumSize: const Size(0, RejiSize.control),
        padding: const EdgeInsets.symmetric(horizontal: 13),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.standard,
        textStyle: RejiText.bodyStrong,
        shape: controlShape,
      ).copyWith(side: focusSide(BorderSide(color: c.lineControl))),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: c.textSoft,
        iconSize: RejiSize.icon,
        fixedSize: const Size.square(RejiSize.control),
        minimumSize: const Size.square(RejiSize.control),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.standard,
        shape: controlShape,
      ).copyWith(side: focusSide(null)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: c.field,
      hintStyle: RejiText.body.copyWith(color: c.textMuted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      border: fieldBorder(c.lineField, 1),
      enabledBorder: fieldBorder(c.lineField, 1),
      focusedBorder: fieldBorder(c.accent, 2),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? c.toggleOn : c.toggleOff,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.accent,
      linearTrackColor: c.line,
      linearMinHeight: 4,
    ),
    extensions: const [RejiColors()],
  );
}

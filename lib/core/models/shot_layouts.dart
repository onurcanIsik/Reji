import '../constants/shot_strings.dart';
import 'shot.dart';
import 'video_brief.dart';

/// Arrangements to start from.
enum ShotLayout {
  textTop(ShotStrings.layoutTop),
  textBottom(ShotStrings.layoutBottom),
  tilted(ShotStrings.layoutTilted),
  close(ShotStrings.layoutClose),
  duo(ShotStrings.layoutDuo);

  const ShotLayout(this.label);

  final String label;
}

typedef ShotPalette = ({int color, int color2, int text});

const shotPalettes = <ShotPalette>[
  (color: 0xFF1B2A6B, color2: 0xFF0B1033, text: 0xFFFFFFFF),
  (color: 0xFF5B3DF5, color2: 0xFF2A1470, text: 0xFFFFFFFF),
  (color: 0xFF0F766E, color2: 0xFF06302E, text: 0xFFFFFFFF),
  (color: 0xFFFF7A59, color2: 0xFFD93A5E, text: 0xFFFFFFFF),
  (color: 0xFFFFD75E, color2: 0xFFF5A623, text: 0xFF1A1408),
  (color: 0xFFF7F3EC, color2: 0xFFE4DACB, text: 0xFF17181C),
  (color: 0xFFE6F0FF, color2: 0xFFBFD6FF, text: 0xFF0D1B3E),
  (color: 0xFF1A1B1F, color2: 0xFF08090A, text: 0xFFFFFFFF),
];

String newShotId() => DateTime.now().microsecondsSinceEpoch.toRadixString(36);

/// Builds a complete image. The whole phone stays inside, except in
/// [ShotLayout.close].
Shot buildShot({
  required String id,
  required VideoLanguage language,
  required ShotLayout layout,
  required ShotBackground background,
  required int textColor,
  required String title,
  String subtitle = '',
  String font = 'Inter',
  String? media,
  double second = 0,
  String? media2,
  double second2 = 0,
  double position = 0,
}) {
  ShotLayer phone(
    String name, {
    double x = 0.5,
    required double y,
    required double size,
    double turn = 0,
    double tilt = 0,
    bool isSecond = false,
  }) => ShotLayer(
    id: name,
    kind: LayerKind.phone,
    x: x,
    y: y,
    size: size,
    turn: turn,
    tilt: tilt,
    color: 0xFF3B3D42,
    media: isSecond ? media2 ?? media : media,
    second: isSecond && media2 != null ? second2 : second,
  );

  final isBottom = layout == ShotLayout.textBottom;
  final hasSubtitle = subtitle.trim().isNotEmpty;
  return Shot(
    id: id,
    position: position,
    language: language,
    background: background,
    layers: [
      ...switch (layout) {
        ShotLayout.textTop => [phone('phone', y: 0.61, size: 0.69)],
        ShotLayout.textBottom => [phone('phone', y: 0.39, size: 0.69)],
        ShotLayout.tilted => [
          phone('phone', y: 0.61, size: 0.68, turn: 5, tilt: -20),
        ],
        ShotLayout.close => [phone('phone', y: 0.79, size: 1.02)],
        ShotLayout.duo => [
          phone(
            'phone-2',
            x: 0.655,
            y: 0.54,
            size: 0.51,
            turn: 7,
            isSecond: true,
          ),
          phone('phone', x: 0.36, y: 0.66, size: 0.53, turn: -5),
        ],
      },
      ShotLayer(
        id: 'title',
        kind: LayerKind.text,
        y: isBottom
            ? (hasSubtitle ? 0.835 : 0.86)
            : (hasSubtitle ? 0.115 : 0.14),
        size: 0.046,
        text: title,
        font: font,
        color: textColor,
      ),
      if (hasSubtitle)
        ShotLayer(
          id: 'subtitle',
          kind: LayerKind.text,
          y: isBottom ? 0.925 : 0.21,
          size: 0.0205,
          width: 0.8,
          text: subtitle,
          font: font,
          weight: 500,
          color: (textColor & 0x00FFFFFF) | 0xD9000000,
          lineHeight: 1.3,
        ),
    ],
  );
}

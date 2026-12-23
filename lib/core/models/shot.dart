import 'dart:convert';

import 'package:equatable/equatable.dart';

import '../constants/shot_strings.dart';
import 'video_brief.dart';

enum ShotSize {
  appStore(ShotStrings.appStore, 1290, 2796, 'app-store'),
  googlePlay(ShotStrings.googlePlay, 1080, 1920, 'google-play');

  const ShotSize(this.label, this.width, this.height, this.folder);

  final String label;
  final int width;
  final int height;
  final String folder;
}

enum ShotFont {
  inter('Inter', isVariable: false),
  montserrat('Montserrat'),
  spaceGrotesk('Space Grotesk'),
  bricolage('Bricolage Grotesque'),
  nunito('Nunito'),
  playfair('Playfair Display'),
  caveat('Caveat');

  const ShotFont(this.family, {this.isVariable = true});

  final String family;
  final bool isVariable;

  /// [family], or the usual one when it is not known.
  static String known(String family) =>
      values.any((font) => font.family == family) ? family : inter.family;
}

enum LayerKind { text, phone, image }

enum ShotAlign { left, center, right }

/// Something on a store image. Positions and sizes are parts of the image, so
/// that a design works for every store.
class ShotLayer extends Equatable {
  const ShotLayer({
    required this.id,
    required this.kind,
    this.x = 0.5,
    this.y = 0.5,
    required this.size,
    this.width = 0.86,
    this.turn = 0,
    this.tilt = 0,
    this.opacity = 1,
    this.text = '',
    this.font = 'Inter',
    this.weight = 700,
    this.color = 0xFFFFFFFF,
    this.align = ShotAlign.center,
    this.lineHeight = 1.14,
    this.media,
    this.second = 0,
    this.path,
    this.hasFrame = true,
    this.radius = 0,
  });

  factory ShotLayer.fromJson(Map<String, dynamic> json) {
    double number(String key, double usual) =>
        (json[key] as num?)?.toDouble() ?? usual;
    return ShotLayer(
      id: json['id'] as String,
      kind: LayerKind.values.byName(json['kind'] as String),
      x: number('x', 0.5),
      y: number('y', 0.5),
      size: number('size', 0.05),
      width: number('width', 0.86),
      turn: number('turn', 0),
      tilt: number('tilt', 0),
      opacity: number('opacity', 1),
      text: json['text'] as String? ?? '',
      font: json['font'] as String? ?? 'Inter',
      weight: json['weight'] as int? ?? 700,
      color: json['color'] as int? ?? 0xFFFFFFFF,
      align: ShotAlign.values.asNameMap()[json['align']] ?? ShotAlign.center,
      lineHeight: number('line_height', 1.14),
      media: json['media'] as String?,
      second: number('second', 0),
      path: json['path'] as String?,
      hasFrame: json['has_frame'] as bool? ?? true,
      radius: number('radius', 0),
    );
  }

  final String id;
  final LayerKind kind;

  /// The middle of the layer.
  final double x;
  final double y;

  /// The size of the letters, or the height of a phone or an image, as a part
  /// of the image's height.
  final double size;

  /// The width of a text box as a part of the image's width.
  final double width;

  /// Degrees in the plane of the image, and around the vertical axis.
  final double turn;
  final double tilt;
  final double opacity;

  final String text;
  final String font;
  final int weight;
  final int color;
  final ShotAlign align;
  final double lineHeight;

  /// The recording on the phone's screen, and the moment to show.
  final String? media;
  final double second;

  /// A picture, used instead of a recording.
  final String? path;
  final bool hasFrame;

  /// Round corners of an image, from 0 to 1.
  final double radius;

  String get title => switch (kind) {
    LayerKind.text when text.trim().isNotEmpty => text.replaceAll('\n', ' '),
    LayerKind.text => ShotStrings.text,
    LayerKind.phone => ShotStrings.phone,
    LayerKind.image => ShotStrings.image,
  };

  ShotLayer copyWith({
    String? id,
    double? x,
    double? y,
    double? size,
    double? width,
    double? turn,
    double? tilt,
    double? opacity,
    String? text,
    String? font,
    int? weight,
    int? color,
    ShotAlign? align,
    double? lineHeight,
    String? Function()? media,
    double? second,
    String? Function()? path,
    bool? hasFrame,
    double? radius,
  }) => ShotLayer(
    id: id ?? this.id,
    kind: kind,
    x: x ?? this.x,
    y: y ?? this.y,
    size: size ?? this.size,
    width: width ?? this.width,
    turn: turn ?? this.turn,
    tilt: tilt ?? this.tilt,
    opacity: opacity ?? this.opacity,
    text: text ?? this.text,
    font: font ?? this.font,
    weight: weight ?? this.weight,
    color: color ?? this.color,
    align: align ?? this.align,
    lineHeight: lineHeight ?? this.lineHeight,
    media: media != null ? media() : this.media,
    second: second ?? this.second,
    path: path != null ? path() : this.path,
    hasFrame: hasFrame ?? this.hasFrame,
    radius: radius ?? this.radius,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind.name,
    'x': x,
    'y': y,
    'size': size,
    'turn': turn,
    'tilt': tilt,
    'opacity': opacity,
    if (kind == LayerKind.text) ...{
      'width': width,
      'text': text,
      'font': font,
      'weight': weight,
      'color': color,
      'align': align.name,
      'line_height': lineHeight,
    } else ...{
      'media': media,
      'second': second,
      'path': path,
      'has_frame': hasFrame,
      'color': color,
      'radius': radius,
    },
  };

  @override
  List<Object?> get props => [
    id,
    kind,
    x,
    y,
    size,
    width,
    turn,
    tilt,
    opacity,
    text,
    font,
    weight,
    color,
    align,
    lineHeight,
    media,
    second,
    path,
    hasFrame,
    radius,
  ];
}

class ShotBackground extends Equatable {
  const ShotBackground({
    required this.color,
    int? color2,
    this.angle = 90,
    this.hasGlow = true,
  }) : color2 = color2 ?? color;

  factory ShotBackground.fromJson(Map<String, dynamic> json) => ShotBackground(
    color: json['color'] as int,
    color2: json['color2'] as int?,
    angle: (json['angle'] as num?)?.toDouble() ?? 90,
    hasGlow: json['has_glow'] as bool? ?? true,
  );

  final int color;
  final int color2;

  /// Degrees, 90 goes from top to bottom.
  final double angle;
  final bool hasGlow;

  ShotBackground copyWith({
    int? color,
    int? color2,
    double? angle,
    bool? hasGlow,
  }) => ShotBackground(
    color: color ?? this.color,
    color2: color2 ?? this.color2,
    angle: angle ?? this.angle,
    hasGlow: hasGlow ?? this.hasGlow,
  );

  Map<String, Object?> toJson() => {
    'color': color,
    'color2': color2,
    'angle': angle,
    'has_glow': hasGlow,
  };

  @override
  List<Object?> get props => [color, color2, angle, hasGlow];
}

/// The design of a store image.
class Shot extends Equatable {
  const Shot({
    required this.id,
    this.position = 0,
    required this.language,
    required this.background,
    required this.layers,
  });

  factory Shot.fromRow(Map<String, Object?> row) {
    final design = jsonDecode(row['design']! as String) as Map<String, dynamic>;
    return Shot(
      id: row['id']! as String,
      position: row['position']! as double,
      language: VideoLanguage.values.byName(row['language']! as String),
      background: ShotBackground.fromJson(
        design['background'] as Map<String, dynamic>,
      ),
      layers: [
        for (final layer in design['layers'] as List)
          ShotLayer.fromJson(layer as Map<String, dynamic>),
      ],
    );
  }

  final String id;

  /// Orders the images.
  final double position;
  final VideoLanguage language;
  final ShotBackground background;

  /// From back to front.
  final List<ShotLayer> layers;

  String get design => jsonEncode({
    'background': background.toJson(),
    'layers': [for (final layer in layers) layer.toJson()],
  });

  Shot copyWith({
    String? id,
    double? position,
    VideoLanguage? language,
    ShotBackground? background,
    List<ShotLayer>? layers,
  }) => Shot(
    id: id ?? this.id,
    position: position ?? this.position,
    language: language ?? this.language,
    background: background ?? this.background,
    layers: layers ?? this.layers,
  );

  @override
  List<Object?> get props => [id, position, language, background, layers];
}

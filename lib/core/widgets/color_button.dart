import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../constants/shot_strings.dart';
import '../theme/reji_theme.dart';

String colorCode(int color) =>
    '#${(color & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

/// Null when [text] is not a color such as `#1B2A6B`.
int? parseColorCode(String text) {
  final code = text.trim().replaceFirst('#', '');
  if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(code)) return null;
  return 0xFF000000 | int.parse(code, radix: 16);
}

/// A swatch that opens a color picker.
class ColorButton extends HookWidget {
  const ColorButton({
    super.key,
    required this.label,
    required this.color,
    this.onStart,
    required this.onChanged,
  });

  final String label;

  /// ARGB. The picker keeps the alpha.
  final int color;

  /// Called once before the first change.
  final VoidCallback? onStart;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;
    final controller = useMemoized(MenuController.new);

    return MenuAnchor(
      controller: controller,
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(c.raised),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(RejiSpace.md)),
        side: WidgetStatePropertyAll(BorderSide(color: c.lineControl)),
      ),
      menuChildren: [
        _Picker(
          color: color,
          onStart: onStart,
          onChanged: (value) =>
              onChanged((color & 0xFF000000) | (value & 0xFFFFFF)),
        ),
      ],
      child: Semantics(
        button: true,
        label: label,
        child: InkWell(
          onTap: () =>
              controller.isOpen ? controller.close() : controller.open(),
          borderRadius: BorderRadius.circular(RejiRadius.control),
          child: Container(
            height: RejiSize.control,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: c.field,
              border: Border.all(color: c.lineField),
              borderRadius: BorderRadius.circular(RejiRadius.control),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: RejiSpace.sm,
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: Color(color | 0xFF000000),
                    border: Border.all(color: c.lineControl),
                    borderRadius: BorderRadius.circular(RejiRadius.clip),
                  ),
                ),
                Text(colorCode(color), style: RejiText.mono),
                const SizedBox(width: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Picker extends HookWidget {
  const _Picker({
    required this.color,
    required this.onStart,
    required this.onChanged,
  });

  final int color;
  final VoidCallback? onStart;
  final ValueChanged<int> onChanged;

  static const _width = 220.0;
  static const _presets = [
    0xFFFFFFFF,
    0xFF17181C,
    0xFF1B2A6B,
    0xFF5B3DF5,
    0xFF2EC4B6,
    0xFF3DDC84,
    0xFFFFD75E,
    0xFFFF7A59,
    0xFFE5486D,
  ];

  @override
  Widget build(BuildContext context) {
    // Kept here because grey has no hue of its own.
    final hsv = useState(HSVColor.fromColor(Color(color | 0xFF000000)));
    final code = useTextEditingController(text: colorCode(color));

    void set(HSVColor value) {
      hsv.value = value;
      final argb = value.toColor().toARGB32();
      code.text = colorCode(argb);
      onChanged(argb);
    }

    Widget area({
      required double height,
      required Decoration decoration,
      Decoration? overlay,
      required Alignment thumb,
      required void Function(double x, double y) onMove,
    }) {
      void move(Offset at) => onMove(
        (at.dx / _width).clamp(0.0, 1.0),
        (at.dy / height).clamp(0.0, 1.0),
      );
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanDown: (details) {
          onStart?.call();
          move(details.localPosition);
        },
        onPanUpdate: (details) => move(details.localPosition),
        child: Container(
          width: _width,
          height: height,
          decoration: decoration,
          foregroundDecoration: overlay,
          child: Align(
            alignment: thumb,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: const [
                  BoxShadow(color: Color(0x99000000), blurRadius: 3),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final radius = BorderRadius.circular(RejiRadius.clip);
    final HSVColor(:hue, :saturation, :value) = hsv.value;
    return SizedBox(
      width: _width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: RejiSpace.md,
        children: [
          Stack(
            children: [
              Container(
                width: _width,
                height: 130,
                decoration: BoxDecoration(
                  borderRadius: radius,
                  gradient: LinearGradient(
                    colors: [
                      Colors.white,
                      HSVColor.fromAHSV(1, hue, 1, 1).toColor(),
                    ],
                  ),
                ),
              ),
              area(
                height: 130,
                decoration: BoxDecoration(
                  borderRadius: radius,
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00000000), Color(0xFF000000)],
                  ),
                ),
                thumb: Alignment(saturation * 2 - 1, 1 - value * 2),
                onMove: (x, y) =>
                    set(hsv.value.withSaturation(x).withValue(1 - y)),
              ),
            ],
          ),
          area(
            height: 14,
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                colors: [
                  for (var hue = 0.0; hue <= 360; hue += 60)
                    HSVColor.fromAHSV(1, hue % 360, 1, 1).toColor(),
                ],
              ),
            ),
            thumb: Alignment(hue / 180 - 1, 0),
            onMove: (x, _) => set(hsv.value.withHue(x * 360)),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final preset in _presets)
                InkWell(
                  onTap: () {
                    onStart?.call();
                    set(HSVColor.fromColor(Color(preset)));
                  },
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 19,
                    height: 19,
                    decoration: BoxDecoration(
                      color: Color(preset),
                      shape: BoxShape.circle,
                      border: Border.all(color: context.reji.lineControl),
                    ),
                  ),
                ),
            ],
          ),
          TextField(
            controller: code,
            style: RejiText.mono,
            maxLength: 7,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[#0-9a-fA-F]')),
            ],
            decoration: const InputDecoration(
              hintText: ShotStrings.hexHint,
              counterText: '',
            ),
            onChanged: (text) {
              final argb = parseColorCode(text);
              if (argb == null) return;
              onStart?.call();
              hsv.value = HSVColor.fromColor(Color(argb));
              onChanged(argb);
            },
          ),
        ],
      ),
    );
  }
}

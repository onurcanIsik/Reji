import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/constants/shot_strings.dart';
import '../../../core/models/shot.dart';
import '../../../core/models/shot_layouts.dart';
import '../../../core/models/timeline.dart';
import '../../../core/theme/reji_theme.dart';
import '../../../core/widgets/color_button.dart';
import '../../../core/widgets/form_row.dart';
import '../../../core/widgets/labeled_slider.dart';
import '../../../core/widgets/reji_segments.dart';
import '../../../core/widgets/reji_select.dart';
import '../../../core/widgets/reji_switch.dart';
import '../repo/shots_provider.dart';

String _percent(double value) => '%${(value * 100).round()}';
String _degrees(double value) => '${value.round()}°';

class ShotProperties extends ConsumerWidget {
  const ShotProperties(this.projectId, {super.key, required this.textFocus});

  final int projectId;
  final FocusNode textFocus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = shotsProvider(projectId);
    final notifier = ref.read(provider.notifier);
    final state = ref.watch(provider);
    final (shot, layer) = (state.shot, state.layer);
    if (shot == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        _Section(
          title: ShotStrings.layers,
          children: [
            Row(
              spacing: RejiSpace.sm,
              children: [
                for (final (label, icon, onPressed) in [
                  (ShotStrings.text, Icons.text_fields, notifier.addText),
                  (ShotStrings.phone, Icons.smartphone, notifier.addPhone),
                  (ShotStrings.image, Icons.image_outlined, notifier.addImage),
                ])
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                      ),
                      onPressed: onPressed,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 6,
                        children: [
                          Icon(icon),
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            Column(
              children: [
                for (final other in shot.layers.reversed)
                  _LayerRow(
                    layer: other,
                    isSelected: other.id == layer?.id,
                    onTap: () => notifier.selectLayer(other.id),
                  ),
              ],
            ),
          ],
        ),
        if (layer == null) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: RejiSpace.xl),
            child: Text(
              ShotStrings.nothingSelected,
              style: RejiText.caption.copyWith(color: context.reji.textMuted),
            ),
          ),
          _Background(shot: shot, notifier: notifier),
        ] else ...[
          Row(
            children: [
              Expanded(
                child: Text(switch (layer.kind) {
                  LayerKind.text => ShotStrings.text,
                  LayerKind.phone => ShotStrings.phone,
                  LayerKind.image => ShotStrings.image,
                }, style: RejiText.section),
              ),
              IconButton(
                tooltip: ShotStrings.moveUp,
                onPressed: () => notifier.raiseLayer(1),
                icon: const Icon(Icons.flip_to_front),
              ),
              IconButton(
                tooltip: ShotStrings.moveDown,
                onPressed: () => notifier.raiseLayer(-1),
                icon: const Icon(Icons.flip_to_back),
              ),
              IconButton(
                tooltip: ShotStrings.duplicate,
                onPressed: notifier.duplicateLayer,
                icon: const Icon(Icons.copy_outlined),
              ),
              IconButton(
                tooltip: AppStrings.delete,
                onPressed: notifier.deleteLayer,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          const SizedBox(height: RejiSpace.sm),
          switch (layer.kind) {
            LayerKind.text => _TextProperties(
              key: ValueKey(layer.id),
              layer: layer,
              fonts: state.fonts,
              focus: textFocus,
              notifier: notifier,
            ),
            LayerKind.phone => _PhoneProperties(
              layer: layer,
              media: state.media,
              notifier: notifier,
            ),
            LayerKind.image => _ImageProperties(
              layer: layer,
              notifier: notifier,
            ),
          },
        ],
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: RejiSpace.xl),
    child: _Rows([Text(title, style: RejiText.section), ...children]),
  );
}

class _Rows extends StatelessWidget {
  const _Rows(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: RejiSpace.md,
    children: children,
  );
}

class _LayerRow extends StatelessWidget {
  const _LayerRow({
    required this.layer,
    required this.isSelected,
    required this.onTap,
  });

  final ShotLayer layer;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: isSelected ? context.reji.selected : Colors.transparent,
    borderRadius: BorderRadius.circular(RejiRadius.control),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(RejiRadius.control),
      child: SizedBox(
        height: RejiSize.controlCompact,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: RejiSpace.sm),
          child: Row(
            spacing: RejiSpace.sm,
            children: [
              Icon(switch (layer.kind) {
                LayerKind.text => Icons.text_fields,
                LayerKind.phone => Icons.smartphone,
                LayerKind.image => Icons.image_outlined,
              }, size: 14),
              Expanded(
                child: Text(
                  layer.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: RejiText.caption,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Background extends StatelessWidget {
  const _Background({required this.shot, required this.notifier});

  final Shot shot;
  final ShotsNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final background = shot.background;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Section(
          title: ShotStrings.layout,
          children: [
            Wrap(
              spacing: RejiSpace.sm,
              runSpacing: RejiSpace.sm,
              children: [
                for (final layout in ShotLayout.values)
                  OutlinedButton(
                    onPressed: () => notifier.applyLayout(layout),
                    child: Text(layout.label),
                  ),
              ],
            ),
            Text(
              ShotStrings.applyLayout,
              style: RejiText.caption.copyWith(color: context.reji.textMuted),
            ),
          ],
        ),
        _Section(
          title: ShotStrings.background,
          children: [
            Wrap(
              spacing: RejiSpace.sm,
              runSpacing: RejiSpace.sm,
              children: [
                for (final (i, palette) in shotPalettes.indexed)
                  Semantics(
                    button: true,
                    label: '${ShotStrings.palettes} ${i + 1}',
                    child: InkWell(
                      onTap: () => notifier.applyPalette(palette),
                      borderRadius: BorderRadius.circular(RejiRadius.control),
                      child: Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            RejiRadius.control,
                          ),
                          border: Border.all(
                            color: palette.color == background.color
                                ? context.reji.accent
                                : context.reji.lineControl,
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(palette.color),
                              Color(palette.color2),
                            ],
                          ),
                        ),
                        child: Text(
                          'Aa',
                          style: RejiText.caption.copyWith(
                            color: Color(palette.text),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            FormRow(
              label: ShotStrings.color,
              child: ColorButton(
                label: ShotStrings.color,
                color: background.color,
                onStart: notifier.remember,
                onChanged: (value) => notifier.changeBackground(
                  shot.background.copyWith(color: value),
                ),
              ),
            ),
            FormRow(
              label: ShotStrings.color2,
              child: ColorButton(
                label: ShotStrings.color2,
                color: background.color2,
                onStart: notifier.remember,
                onChanged: (value) => notifier.changeBackground(
                  shot.background.copyWith(color2: value),
                ),
              ),
            ),
            LabeledSlider(
              label: ShotStrings.angle,
              value: background.angle,
              min: 0,
              max: 360,
              format: _degrees,
              onStart: notifier.remember,
              onChanged: (value) =>
                  notifier.changeBackground(background.copyWith(angle: value)),
            ),
            FormRow(
              label: ShotStrings.glow,
              child: RejiSwitch(
                label: ShotStrings.glow,
                value: background.hasGlow,
                onChanged: (value) {
                  notifier.remember();
                  notifier.changeBackground(
                    background.copyWith(hasGlow: value),
                  );
                },
              ),
            ),
            OutlinedButton(
              onPressed: notifier.applyLookToAll,
              child: const Text(ShotStrings.applyToAll),
            ),
          ],
        ),
      ],
    );
  }
}

class _TextProperties extends HookWidget {
  const _TextProperties({
    super.key,
    required this.layer,
    required this.fonts,
    required this.focus,
    required this.notifier,
  });

  final ShotLayer layer;
  final List<String> fonts;
  final FocusNode focus;
  final ShotsNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final controller = useTextEditingController(text: layer.text);
    useEffect(() {
      // Undo changes the text from outside.
      if (controller.text != layer.text) controller.text = layer.text;
      return null;
    }, [layer.text]);
    useEffect(() {
      void onFocus() {
        if (focus.hasFocus) notifier.remember();
      }

      focus.addListener(onFocus);
      return () => focus.removeListener(onFocus);
    }, [focus]);

    void change(ShotLayer changed) {
      notifier.remember();
      notifier.changeLayer(changed);
    }

    return _Rows([
      TextField(
        controller: controller,
        focusNode: focus,
        minLines: 2,
        maxLines: 5,
        style: RejiText.body,
        onChanged: (text) => notifier.changeLayer(layer.copyWith(text: text)),
      ),
      FormRow(
        label: ShotStrings.font,
        child: RejiSelect(
          options: {
            for (final font in ShotFont.values) font.family: font.family,
            for (final family in fonts) family: family,
            if (!ShotFont.values.any((font) => font.family == layer.font) &&
                !fonts.contains(layer.font))
              layer.font: layer.font,
          },
          selected: layer.font,
          onSelected: (font) => change(layer.copyWith(font: font)),
        ),
      ),
      FormRow(
        label: '',
        child: OutlinedButton.icon(
          onPressed: notifier.addFont,
          icon: const Icon(Icons.add),
          label: const Text(ShotStrings.addFont),
        ),
      ),
      FormRow(
        label: ShotStrings.weight,
        child: RejiSelect(
          options: const {
            400: ShotStrings.regular,
            500: ShotStrings.medium,
            600: ShotStrings.semiBold,
            700: ShotStrings.bold,
            800: ShotStrings.extraBold,
          },
          selected: layer.weight.clamp(400, 800) ~/ 100 * 100,
          onSelected: (weight) => change(layer.copyWith(weight: weight)),
        ),
      ),
      FormRow(
        label: ShotStrings.color,
        child: ColorButton(
          label: ShotStrings.color,
          color: layer.color,
          onStart: notifier.remember,
          onChanged: (color) =>
              notifier.changeLayer(layer.copyWith(color: color)),
        ),
      ),
      FormRow(
        label: ShotStrings.align,
        child: RejiSegments(
          options: const {
            ShotAlign.left: ShotStrings.left,
            ShotAlign.center: ShotStrings.center,
            ShotAlign.right: ShotStrings.right,
          },
          selected: layer.align,
          onSelected: (align) => change(layer.copyWith(align: align)),
        ),
      ),
      LabeledSlider(
        label: ShotStrings.fontSize,
        value: layer.size * 1000,
        min: 8,
        max: 140,
        format: (value) => '${value.round()}',
        onStart: notifier.remember,
        onChanged: (value) =>
            notifier.changeLayer(layer.copyWith(size: value / 1000)),
      ),
      LabeledSlider(
        label: ShotStrings.boxWidth,
        value: layer.width,
        min: 0.1,
        max: 1.2,
        format: _percent,
        onStart: notifier.remember,
        onChanged: (value) =>
            notifier.changeLayer(layer.copyWith(width: value)),
      ),
      LabeledSlider(
        label: ShotStrings.lineHeight,
        value: layer.lineHeight,
        min: 0.8,
        max: 2,
        format: _percent,
        onStart: notifier.remember,
        onChanged: (value) =>
            notifier.changeLayer(layer.copyWith(lineHeight: value)),
      ),
      _Turn(layer: layer, notifier: notifier),
    ]);
  }
}

class _PhoneProperties extends StatelessWidget {
  const _PhoneProperties({
    required this.layer,
    required this.media,
    required this.notifier,
  });

  final ShotLayer layer;
  final List<MediaItem> media;
  final ShotsNotifier notifier;

  static const _none = '';

  @override
  Widget build(BuildContext context) {
    final item = media.where((item) => item.name == layer.media).firstOrNull;
    final length = (item?.length?.inMilliseconds ?? 0) / 1000;

    return _Rows([
      FormRow(
        label: ShotStrings.source,
        child: RejiSelect(
          options: {
            if (item == null || layer.path != null)
              _none: layer.path == null
                  ? ShotStrings.none
                  : ShotStrings.ownImage,
            for (final item in media) item.name: item.name,
          },
          selected: item == null || layer.path != null ? _none : item.name,
          onSelected: (name) {
            if (name == _none) return;
            notifier.remember();
            notifier.changeLayer(
              layer.copyWith(media: () => name, second: 0, path: () => null),
            );
          },
        ),
      ),
      if (layer.path == null && length > 0.2)
        LabeledSlider(
          label: ShotStrings.moment,
          value: layer.second,
          min: 0,
          max: length - 0.1,
          format: (value) => '${value.toStringAsFixed(1)} sn',
          onStart: notifier.remember,
          onChanged: (value) =>
              notifier.changeLayer(layer.copyWith(second: value)),
        ),
      FormRow(
        label: '',
        child: OutlinedButton(
          onPressed: notifier.replacePicture,
          child: const Text(ShotStrings.pickImage),
        ),
      ),
      FormRow(
        label: ShotStrings.frame,
        child: RejiSwitch(
          label: ShotStrings.frame,
          value: layer.hasFrame,
          onChanged: (value) {
            notifier.remember();
            notifier.changeLayer(layer.copyWith(hasFrame: value));
          },
        ),
      ),
      if (layer.hasFrame)
        FormRow(
          label: ShotStrings.frameColor,
          child: ColorButton(
            label: ShotStrings.frameColor,
            color: layer.color,
            onStart: notifier.remember,
            onChanged: (color) =>
                notifier.changeLayer(layer.copyWith(color: color)),
          ),
        ),
      _Size(layer: layer, max: 1.4, notifier: notifier),
      _Turn(layer: layer, notifier: notifier),
    ]);
  }
}

class _ImageProperties extends StatelessWidget {
  const _ImageProperties({required this.layer, required this.notifier});

  final ShotLayer layer;
  final ShotsNotifier notifier;

  @override
  Widget build(BuildContext context) => _Rows([
    OutlinedButton(
      onPressed: notifier.replacePicture,
      child: const Text(ShotStrings.pickImage),
    ),
    _Size(layer: layer, max: 1.4, notifier: notifier),
    LabeledSlider(
      label: ShotStrings.corners,
      value: layer.radius,
      min: 0,
      max: 1,
      format: _percent,
      onStart: notifier.remember,
      onChanged: (value) => notifier.changeLayer(layer.copyWith(radius: value)),
    ),
    _Turn(layer: layer, notifier: notifier),
  ]);
}

class _Size extends StatelessWidget {
  const _Size({required this.layer, required this.max, required this.notifier});

  final ShotLayer layer;
  final double max;
  final ShotsNotifier notifier;

  @override
  Widget build(BuildContext context) => LabeledSlider(
    label: ShotStrings.fontSize,
    value: layer.size,
    min: 0.03,
    max: max,
    format: _percent,
    onStart: notifier.remember,
    onChanged: (value) => notifier.changeLayer(layer.copyWith(size: value)),
  );
}

class _Turn extends StatelessWidget {
  const _Turn({required this.layer, required this.notifier});

  final ShotLayer layer;
  final ShotsNotifier notifier;

  @override
  Widget build(BuildContext context) => _Rows([
    LabeledSlider(
      label: ShotStrings.turn,
      value: layer.turn,
      min: -45,
      max: 45,
      format: _degrees,
      onStart: notifier.remember,
      onChanged: (value) => notifier.changeLayer(layer.copyWith(turn: value)),
    ),
    LabeledSlider(
      label: ShotStrings.tilt,
      value: layer.tilt,
      min: -45,
      max: 45,
      format: _degrees,
      onStart: notifier.remember,
      onChanged: (value) => notifier.changeLayer(layer.copyWith(tilt: value)),
    ),
    LabeledSlider(
      label: ShotStrings.opacity,
      value: layer.opacity,
      min: 0,
      max: 1,
      format: _percent,
      onStart: notifier.remember,
      onChanged: (value) =>
          notifier.changeLayer(layer.copyWith(opacity: value)),
    ),
  ]);
}

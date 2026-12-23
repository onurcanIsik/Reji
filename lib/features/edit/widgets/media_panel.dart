import 'dart:io';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/labels.dart';
import '../../../core/models/timeline.dart';
import '../../../core/theme/reji_theme.dart';
import '../../../core/utils/time_format.dart';
import '../../../core/widgets/reji_dialog.dart';
import 'media_thumbnail.dart';

class MediaPanel extends StatelessWidget {
  const MediaPanel(
    this.media, {
    super.key,
    this.pointedName,
    required this.spotKey,
    required this.onImport,
    required this.onDrop,
    required this.onAdd,
  });

  final List<MediaItem> media;
  final VoidCallback onImport;
  final ValueChanged<List<String>> onDrop;
  final ValueChanged<MediaItem> onAdd;

  /// The media under Claude's cursor.
  final String? pointedName;
  final Key spotKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DropTarget(
      onDragDone: (details) =>
          onDrop([for (final file in details.files) file.path]),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 10, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.media,
                    style: RejiText.bodyStrong.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.editAddMedia,
                  onPressed: onImport,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              itemExtent: 56,
              itemCount: media.length,
              itemBuilder: (_, index) => _MediaRow(
                media[index],
                onAdd: () => onAdd(media[index]),
                spotKey: media[index].name == pointedName ? spotKey : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MediaRow extends StatelessWidget {
  const _MediaRow(this.item, {this.spotKey, required this.onAdd});

  final MediaItem item;
  final VoidCallback onAdd;
  final Key? spotKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = RejiText.caption.copyWith(color: context.reji.textMuted);

    final isPicture = item.kind == MediaKind.image;
    final isAudio = item.kind.isAudio;

    return Row(
      spacing: 10,
      children: [
        Container(
          key: spotKey,
          width: 28,
          height: 44,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: isAudio ? context.reji.clipNarration : Color(item.color),
            borderRadius: BorderRadius.circular(3),
          ),
          child: isAudio
              ? Icon(Icons.graphic_eq, size: 14, color: context.reji.onClip)
              : isPicture
              ? _Picture(item)
              : MediaThumbnail(item),
        ),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                style: RejiText.bodyStrong,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                [
                  item.kind.label(context.l10n),
                  if (item.length case final length?) shortTime(length),
                ].join(' · '),
                style: muted,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: l10n.editAddToVideo,
          onPressed: onAdd,
          icon: const Icon(Icons.playlist_add),
        ),
      ],
    );
  }
}

/// Opens large when tapped.
class _Picture extends StatelessWidget {
  const _Picture(this.item);

  final MediaItem item;

  @override
  Widget build(BuildContext context) {
    final path = item.path;
    if (path == null || !File(path).existsSync()) return const SizedBox();
    // A new picture can have the same name as the old one.
    final key = ValueKey(File(path).lastModifiedSync());

    return GestureDetector(
      onTap: () => showRejiDialog<void>(
        context,
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Padding(
            padding: const EdgeInsets.all(RejiSpace.xxl),
            child: Image.file(File(path), key: key),
          ),
        ),
      ),
      child: Image.file(
        File(path),
        key: key,
        fit: BoxFit.cover,
        cacheWidth: 84,
      ),
    );
  }
}

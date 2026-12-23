import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/labels.dart';
import '../../../core/models/timeline.dart';
import '../../../core/theme/reji_theme.dart';
import '../../edit/widgets/media_thumbnail.dart';

class MediaGrid extends StatelessWidget {
  const MediaGrid(this.media, {super.key});

  final List<MediaItem> media;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Text(l10n.media, style: RejiText.section),
        if (media.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: RejiSpace.xxl),
            child: Text(
              l10n.appsNoMedia,
              textAlign: TextAlign.center,
              style: RejiText.body.copyWith(color: context.reji.textMuted),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            primary: false,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 164,
              mainAxisExtent: 241,
              crossAxisSpacing: 14,
              mainAxisSpacing: RejiSpace.lg,
            ),
            itemCount: media.length,
            itemBuilder: (_, index) => _MediaCard(media[index]),
          ),
      ],
    );
  }
}

class _MediaCard extends StatelessWidget {
  const _MediaCard(this.item);

  final MediaItem item;

  @override
  Widget build(BuildContext context) {
    final c = context.reji;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: c.canvas,
              border: Border.all(color: c.line),
              borderRadius: BorderRadius.circular(RejiRadius.control),
            ),
            child: MediaThumbnail(item),
          ),
        ),
        const SizedBox(height: RejiSpace.sm),
        Text(
          item.name,
          style: RejiText.bodyStrong,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          item.summary(context.l10n),
          style: RejiText.caption.copyWith(color: c.textMuted),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

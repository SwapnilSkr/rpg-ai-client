import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/nexus_theme.dart';
import '../release_note.dart';

/// One card describing a feature or fix in a release note.
///
/// Features a void2 surface, hairline goldDim border at 25%, radius 16,
/// steady 18 px inner padding, an optional 16:9 image at the top that fades in
/// from the card colour without layout jump, and parchment typography.
class WhatsNewCard extends StatelessWidget {
  final ReleaseNoteItem item;

  const WhatsNewCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: EverloreTheme.void2,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: EverloreTheme.goldDim.withValues(alpha: 0.25),
          width: 0.8,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (item.imageUrl != null && item.imageUrl!.isNotEmpty)
            WhatsNewCardImage(imageUrl: item.imageUrl!),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.heading,
                  style: EverloreTheme.aiText.copyWith(
                    fontSize: 20,
                    color: EverloreTheme.parchment,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item.body,
                  style: EverloreTheme.ui(
                    size: 15,
                    color: EverloreTheme.parchment.withValues(alpha: 0.85),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 16:9 image at the top of a card, reserving its space before loading so
/// there is no layout jump. It fades in from the card colour and quietly leaves
/// out a failed image without ever showing a grey box.
class WhatsNewCardImage extends StatelessWidget {
  final String imageUrl;

  const WhatsNewCardImage({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(15.5)),
        child: CachedNetworkImage(
          imageUrl: imageUrl,
          fit: BoxFit.cover,
          alignment: Alignment.center,
          fadeInDuration: const Duration(milliseconds: 250),
          fadeOutDuration: const Duration(milliseconds: 150),
          placeholder: (context, url) => const ColoredBox(
            color: EverloreTheme.void2,
            child: SizedBox.expand(),
          ),
          errorWidget: (context, url, error) => const ColoredBox(
            color: EverloreTheme.void2,
            child: SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

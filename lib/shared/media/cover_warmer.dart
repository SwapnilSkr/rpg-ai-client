import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart'
    show CachedNetworkImageProvider;
import 'package:flutter/foundation.dart';

import '../models/world_template.dart';
import '../widgets/everlore_network_image.dart';

/// Warms covers into the disk cache. Screens take one so a test can fake it.
typedef CoverWarmer =
    Future<void> Function(Iterable<String> urls, {Duration timeout});

/// Downloads one url into the cache [CachedNetworkImage] reads.
typedef CoverFetcher = Future<void> Function(String url);

const Duration coverWarmTimeout = Duration(milliseconds: 1500);

Future<void> _fetchIntoDefaultCache(String url) async {
  // The default cache manager is the one CachedNetworkImage uses, so the card
  // later finds the file on disk instead of downloading it.
  await CachedNetworkImageProvider.defaultCacheManager.getSingleFile(url);
}

/// Downloads every distinct non-empty url in parallel and completes when all
/// are done or [timeout] has passed, whichever comes first. A slow download
/// keeps going in the background and still lands in the cache. Never throws:
/// a failed cover just loads (or fails) in its card as before.
///
/// [fetch] is for tests; production reads the default cache manager.
Future<void> warmCovers(
  Iterable<String> urls, {
  Duration timeout = coverWarmTimeout,
  @visibleForTesting CoverFetcher? fetch,
}) async {
  final unique = urls.where((u) => u.isNotEmpty).toSet();
  if (unique.isEmpty) return;
  final doFetch = fetch ?? _fetchIntoDefaultCache;
  final all = Future.wait(
    unique.map((u) async {
      try {
        await doFetch(u);
      } catch (_) {}
    }),
  );
  try {
    await all.timeout(timeout);
  } on TimeoutException {
    // Enough waiting; the rest finishes on its own.
  } catch (_) {}
}

/// The default warmer; screens use it unless a test passes another.
Future<void> defaultCoverWarmer(
  Iterable<String> urls, {
  Duration timeout = coverWarmTimeout,
}) => warmCovers(urls, timeout: timeout);

/// The url a card [width] dp wide will actually load for [template], so
/// warming fetches the same file the card shows (same rule as the widget, see
/// [coverUrlForBox]). Empty when the template has no cover.
String coverUrlForCard(
  WorldTemplate template, {
  required double width,
  required double devicePixelRatio,
}) {
  if (template.imageUrl.isEmpty) return '';
  return coverUrlForBox(
    imageUrl: template.imageUrl,
    thumbUrl: template.imageThumbUrl,
    boxWidth: width,
    devicePixelRatio: devicePixelRatio,
  );
}

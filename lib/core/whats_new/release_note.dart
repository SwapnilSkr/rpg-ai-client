import 'package:equatable/equatable.dart';

import '../network/api_client.dart';

/// One card of a release note.
class ReleaseNoteItem extends Equatable {
  final String heading;
  final String body;

  /// https only; null when the item has no picture (or a bad one).
  final String? imageUrl;

  const ReleaseNoteItem({
    required this.heading,
    required this.body,
    this.imageUrl,
  });

  @override
  List<Object?> get props => [heading, body, imageUrl];
}

/// What `GET /app/whats-new/:build` says about a published release. Words
/// only; the player never sees ids or flags here.
class ReleaseNote extends Equatable {
  final int build;
  final String version;
  final String title;
  final String? intro;
  final List<ReleaseNoteItem> items;
  final DateTime publishedAt;

  const ReleaseNote({
    required this.build,
    required this.version,
    required this.title,
    this.intro,
    required this.items,
    required this.publishedAt,
  });

  /// Null for anything that is not the contract: a bad payload reads as "no
  /// note", never a half-trusted one. Only the optional parts (intro, an
  /// item's picture) are forgiven when absent or the wrong type.
  static ReleaseNote? tryParse(Object? json) {
    if (json is! Map) return null;
    final build = json['build'];
    final version = json['version'];
    final title = json['title'];
    final published = json['published_at'];
    final items = json['items'];
    if (build is! int || build <= 0) return null;
    if (version is! String || version.isEmpty) return null;
    if (title is! String || title.isEmpty) return null;
    final at = published is String ? DateTime.tryParse(published) : null;
    if (at == null) return null;
    if (items is! List || items.isEmpty) return null;
    final parsed = <ReleaseNoteItem>[];
    for (final raw in items) {
      if (raw is! Map) return null;
      final heading = raw['heading'];
      final body = raw['body'];
      if (heading is! String || heading.isEmpty) return null;
      if (body is! String || body.isEmpty) return null;
      final image = raw['image_url'];
      String? imageUrl;
      if (image is String) {
        final uri = Uri.tryParse(image);
        if (uri != null && uri.scheme == 'https' && uri.host.isNotEmpty) {
          imageUrl = image;
        }
      }
      parsed.add(
        ReleaseNoteItem(heading: heading, body: body, imageUrl: imageUrl),
      );
    }
    final intro = json['intro'];
    return ReleaseNote(
      build: build,
      version: version,
      title: title,
      intro: intro is String && intro.isNotEmpty ? intro : null,
      items: List<ReleaseNoteItem>.unmodifiable(parsed),
      publishedAt: at,
    );
  }

  @override
  List<Object?> get props => [build, version, title, intro, items, publishedAt];
}

/// The note for [build], or null when there is none (a 404, a draft, a bad
/// payload). Any other failure (offline, a timeout) throws so a caller can
/// tell "not there" from "could not ask". The time limit is on the network
/// call only.
Future<ReleaseNote?> fetchReleaseNote(
  int build, {
  Future<dynamic> Function(String path)? fetch,
  Duration timeout = const Duration(seconds: 8),
}) async {
  try {
    final raw = await (fetch ?? ApiClient.get)(
      '/app/whats-new/$build',
    ).timeout(timeout);
    final note = ReleaseNote.tryParse(raw);
    // A note for another build is not the one asked for.
    return note != null && note.build == build ? note : null;
  } on ApiException catch (e) {
    if (e.statusCode == 404) return null;
    rethrow;
  }
}

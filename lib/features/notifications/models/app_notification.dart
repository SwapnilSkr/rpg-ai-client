import 'package:equatable/equatable.dart';

import '../../../core/l10n/l10n.dart';

/// The kinds the app knows how to open. Anything else the server sends later
/// stays in the list and is only marked read when tapped.
enum NotificationKind {
  groupDirect('group_direct'),
  groupSelfie('group_selfie'),
  filmReady('film_ready'),
  storyReply('story_reply'),
  appUpdate('app_update'),
  whatsNew('whats_new');

  const NotificationKind(this.wire);
  final String wire;

  static NotificationKind? fromWire(String? value) {
    for (final kind in values) {
      if (kind.wire == value) return kind;
    }
    return null;
  }
}

/// One row of the player's notifications, as `GET /notifications` and the
/// live `notification` frame carry it.
class AppNotification extends Equatable {
  final String id;

  /// The raw type; [kind] is null for one this build does not know.
  final String type;
  final String instanceId;
  final String? characterId;

  /// `room` or `direct`, for group saves.
  final String? thread;
  final String? mediaId;
  final String title;
  final String body;

  /// The person a row is about (a character's name), when it names one. The
  /// app words the row itself from this and the kind.
  final String? speaker;
  final String? imageUrl;

  /// The build a `whats_new` row describes; null for every other kind.
  final int? releaseBuild;
  final DateTime createdAt;
  final DateTime? readAt;

  const AppNotification({
    required this.id,
    required this.type,
    required this.instanceId,
    this.characterId,
    this.thread,
    this.mediaId,
    required this.title,
    required this.body,
    this.speaker,
    this.imageUrl,
    this.releaseBuild,
    required this.createdAt,
    this.readAt,
  });

  NotificationKind? get kind => NotificationKind.fromWire(type);
  bool get isUnread => readAt == null;

  AppNotification asRead(DateTime at) => AppNotification(
    id: id,
    type: type,
    instanceId: instanceId,
    characterId: characterId,
    thread: thread,
    mediaId: mediaId,
    title: title,
    body: body,
    speaker: speaker,
    imageUrl: imageUrl,
    releaseBuild: releaseBuild,
    createdAt: createdAt,
    readAt: readAt ?? at,
  );

  AppNotification asUnread() => AppNotification(
    id: id,
    type: type,
    instanceId: instanceId,
    characterId: characterId,
    thread: thread,
    mediaId: mediaId,
    title: title,
    body: body,
    speaker: speaker,
    imageUrl: imageUrl,
    releaseBuild: releaseBuild,
    createdAt: createdAt,
  );

  /// Null when the row cannot be shown at all (no id, no time). Optional keys
  /// that are absent, empty or not text read as unset.
  static AppNotification? parse(Object? raw) {
    if (raw is! Map) return null;
    String? text(String key) {
      final v = raw[key];
      return v is String && v.isNotEmpty ? v : null;
    }

    final rawSpeaker = raw['speaker'];
    final speakerText = rawSpeaker is String && rawSpeaker.trim().isNotEmpty
        ? rawSpeaker
        : null;
    final id = text('id');
    final type = text('type');
    final created = DateTime.tryParse(text('created_at') ?? '');
    if (id == null || type == null || created == null) return null;
    final kind = NotificationKind.fromWire(type);
    final instanceId = text('instance_id');
    int? releaseBuild;
    final rb = raw['release_build'];
    if (rb is int && rb > 0) releaseBuild = rb;
    if (kind == NotificationKind.whatsNew) {
      // The one kind with no save: it points at a release, so it is that or
      // nothing.
      if (releaseBuild == null) return null;
    } else {
      // A story row opens a save; without one there is nothing to open.
      final needsSave = kind != null && kind != NotificationKind.appUpdate;
      if (needsSave && instanceId == null) return null;
      releaseBuild = null;
    }
    return AppNotification(
      id: id,
      type: type,
      instanceId: instanceId ?? '',
      characterId: text('character_id'),
      thread: text('thread'),
      mediaId: text('media_id'),
      title: text('title') ?? '',
      body: text('body') ?? '',
      speaker: speakerText,
      imageUrl: text('image_url'),
      releaseBuild: releaseBuild,
      createdAt: created,
      readAt: DateTime.tryParse(text('read_at') ?? ''),
    );
  }

  @override
  List<Object?> get props => [
    id,
    type,
    instanceId,
    characterId,
    thread,
    mediaId,
    title,
    body,
    speaker,
    imageUrl,
    releaseBuild,
    createdAt,
    readAt,
  ];
}

/// One page of `GET /notifications`.
class NotificationsPage {
  final List<AppNotification> items;
  final int unread;

  /// The server's page size is 30; fewer than that means the end.
  final bool hasMore;

  const NotificationsPage({
    required this.items,
    required this.unread,
    required this.hasMore,
  });
}

/// The words under a bell row's title, in the app's language. The server
/// writes English; every other language is worded here from the row's kind and
/// the person it is about, so a row never mixes languages.
String bellBody(AppNotification item, AppLocalizations l10n) {
  if (l10n.localeName.startsWith('en')) return item.body;
  switch (item.kind) {
    case NotificationKind.filmReady:
      return l10n.notificationsBodyFilmReady;
    case NotificationKind.storyReply:
      final speaker = item.speaker;
      if (speaker != null) return l10n.notificationsBodyReplied(speaker);
      // A solo save's row is never named; an older group row (it has a
      // thread) keeps the server's words.
      if (item.thread == null) return l10n.notificationsBodyStoryMovedOn;
      return item.body;
    case NotificationKind.groupDirect:
      return l10n.notificationsBodyMessage(item.speaker ?? item.title);
    case NotificationKind.groupSelfie:
      return l10n.notificationsBodyPicture(item.speaker ?? item.title);
    case NotificationKind.whatsNew:
    case NotificationKind.appUpdate:
    case null:
      return item.body;
  }
}

import '../../../core/network/api_client.dart';
import '../../../shared/models/event.dart';
import '../../../shared/story_language.dart';
import '../../../shared/models/memory.dart';
import '../../../shared/models/character_profile.dart';
import '../../../shared/models/relation_candidate.dart';
import 'calendar_data.dart';
import 'location_journal.dart';
import 'relationship_ledger.dart';
import 'threads_data.dart';
import 'recap_data.dart';

/// A player protagonist from another save of the same GM template. This is a
/// copy source, never a shared mutable character card.
class ReusableProtagonist {
  final String sourceInstanceId;
  final String name;
  final String identity;
  final String appearance;

  const ReusableProtagonist({
    required this.sourceInstanceId,
    required this.name,
    this.identity = '',
    this.appearance = '',
  });

  factory ReusableProtagonist.fromJson(Map<String, dynamic> json) {
    return ReusableProtagonist(
      sourceInstanceId: (json['source_instance_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      identity: (json['identity'] ?? '').toString(),
      appearance: (json['appearance'] ?? '').toString(),
    );
  }
}

class ChronicleRepository {
  static Future<Map<String, dynamic>> getEvents(
    String instanceId, {
    int page = 1,
    int limit = 50,
    int? beforeSequence,
    String? type,
  }) async {
    String path = '/chronicle/events/$instanceId?page=$page&limit=$limit';
    if (beforeSequence != null) path += '&before_sequence=$beforeSequence';
    if (type != null) path += '&type=$type';
    final response = await ApiClient.get(path);
    final events = (response['events'] as List)
        .map((e) => GameEvent.fromJson(e))
        .toList();
    return {
      'events': events,
      'total': response['total'],
      'page': response['page'],
      'hasOlder': response['hasOlder'] == true,
    };
  }

  static Future<Map<String, dynamic>> getMemoriesPage(
    String instanceId, {
    bool includeArchived = false,
    String? query,
    String? type,
    int? minImportance,
    bool unresolvedOnly = false,
    int page = 1,
    int limit = 20,
  }) async {
    final params = <String, String>{
      'include_archived': '$includeArchived',
      'page': '$page',
      'limit': '$limit',
    };
    if (query != null && query.trim().isNotEmpty) params['q'] = query.trim();
    if (type != null && type.isNotEmpty) params['type'] = type;
    if (minImportance != null) params['min_importance'] = '$minImportance';
    if (unresolvedOnly) params['unresolved'] = 'true';
    final qs = params.entries
        .map((e) => '${e.key}=${Uri.encodeQueryComponent(e.value)}')
        .join('&');
    final response = await ApiClient.get('/chronicle/memories/$instanceId?$qs');
    // Backend may still return a bare list; normalize to paged shape.
    if (response is List) {
      final list = response.map((e) => Memory.fromJson(e)).toList();
      return {
        'memories': list,
        'total': list.length,
        'page': page,
        'hasMore': false,
      };
    }
    final map = Map<String, dynamic>.from(response as Map);
    final raw =
        (map['memories'] as List?) ?? (map['items'] as List?) ?? const [];
    final list = raw.map((e) => Memory.fromJson(e)).toList();
    return {
      'memories': list,
      'total': (map['total'] as num?)?.toInt() ?? list.length,
      'page': (map['page'] as num?)?.toInt() ?? page,
      'hasMore':
          map['hasMore'] == true ||
          (map['has_more'] == true) ||
          ((map['total'] as num?)?.toInt() ?? list.length) >
              list.length + (page - 1) * limit,
    };
  }

  static Future<List<Memory>> getMemories(
    String instanceId, {
    bool includeArchived = false,
    String? query,
    String? type,
    int? minImportance,
    bool unresolvedOnly = false,
  }) async {
    final page = await getMemoriesPage(
      instanceId,
      includeArchived: includeArchived,
      query: query,
      type: type,
      minImportance: minImportance,
      unresolvedOnly: unresolvedOnly,
      page: 1,
      limit: 200,
    );
    return page['memories'] as List<Memory>;
  }

  static Future<void> editMemory(
    String memoryId, {
    required String text,
    String? type,
    int? importance,
  }) async {
    await ApiClient.put(
      '/chronicle/memory/$memoryId',
      body: {
        'text': text,
        if (type != null) 'type': type,
        if (importance != null) 'importance': importance,
      },
    );
  }

  static Future<void> deleteMemory(String memoryId) async {
    await ApiClient.delete('/chronicle/memory/$memoryId');
  }

  /// Edits a turn and returns the server-regenerated chips, scene presence, and
  /// trackable mentions when the narrative changed (all null/absent when only the
  /// player input was edited).
  static Future<
    ({
      List<Choice> choices,
      List<String> presentCharacters,
      List<TrackableMention>? trackableMentions,
    })?
  >
  editEvent(String eventId, {String? aiResponse, String? playerInput}) async {
    final response = await ApiClient.put(
      '/chronicle/event/$eventId',
      body: {
        if (aiResponse != null) 'ai_response': aiResponse,
        if (playerInput != null) 'player_input': playerInput,
      },
    );
    if (response['choices'] == null && response['present_characters'] == null) {
      return null;
    }
    return (
      choices: Choice.listFromAny(response['choices']),
      presentCharacters: GameEvent.presentFromAny(
        response['present_characters'],
      ),
      trackableMentions: TrackableMention.listFromAny(
        response['trackable_mentions'],
      ),
    );
  }

  static Future<GameEvent> replayEvent(String eventId) async {
    final response = await ApiClient.post('/chronicle/replay/$eventId');
    return GameEvent.fromJson(Map<String, dynamic>.from(response['event']));
  }

  static Future<GameEvent> selectReplayVariant(
    String eventId,
    int variantIndex,
  ) async {
    final response = await ApiClient.post(
      '/chronicle/replay/select/$eventId',
      body: {'variant_index': variantIndex},
    );
    return GameEvent.fromJson(Map<String, dynamic>.from(response['event']));
  }

  /// Almanac payload: calendars, timeline branches, the current story-time
  /// cursor, and all time-anchored events. Backed by GET /chronicle/calendar.
  static Future<CalendarData> getCalendar(String instanceId) async {
    final response = await ApiClient.get('/chronicle/calendar/$instanceId');
    return CalendarData.fromJson(Map<String, dynamic>.from(response as Map));
  }

  /// "Story so far" re-entry recap: prose spine + open threads + bonds + place.
  static Future<RecapData> getRecap(String instanceId) async {
    final response = await ApiClient.get('/chronicle/recap/$instanceId');
    return RecapData.fromJson(Map<String, dynamic>.from(response as Map));
  }

  /// Open and recently-resolved story threads (promises/conflicts/questions).
  static Future<ThreadsData> getThreads(String instanceId) async {
    final response = await ApiClient.get('/chronicle/threads/$instanceId');
    return ThreadsData.fromJson(Map<String, dynamic>.from(response as Map));
  }

  /// Per-character standing toward the player: meters, disposition, and the
  /// narrative moments that shifted each bond.
  static Future<RelationshipLedger> getRelationships(String instanceId) async {
    final response = await ApiClient.get(
      '/chronicle/relationships/$instanceId',
    );
    return RelationshipLedger.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }

  static Future<Map<String, String>> getConfirmedKinship(
    String instanceId,
  ) async {
    final response = await ApiClient.get('/chronicle/kinship/$instanceId');
    return Map<String, dynamic>.from(
      response['relations'] as Map? ?? const {},
    ).map((key, value) => MapEntry(key, value.toString()));
  }

  static Future<void> setKinship(
    String instanceId, {
    required String character,
    required String relation,
    required bool correction,
    String? replacesRelation,
  }) => ApiClient.post(
    '/chronicle/kinship/$instanceId',
    body: {
      'character': character,
      'relation': relation,
      'correction': correction,
      if (replacesRelation != null) 'replaces_relation': replacesRelation,
    },
  );

  static Future<List<RelationCandidate>> getRelationCandidates(
    String instanceId,
  ) async {
    final response = await ApiClient.get(
      '/chronicle/relation-candidates/$instanceId',
    );
    return ((response['candidates'] as List?) ?? const [])
        .map(
          (item) => RelationCandidate.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }

  static Future<void> resolveRelationCandidate(
    String candidateId, {
    required String action,
    String? relation,
  }) => ApiClient.post(
    '/chronicle/relation-candidate/$candidateId/resolve',
    body: {if (relation != null) 'relation': relation, 'action': action},
  );

  /// "What this character remembers about you" — the memories a character is
  /// part of, via entity subject/object links.
  static Future<CharacterMemories> getCharacterMemories(
    String instanceId,
    String characterId,
  ) async {
    final response = await ApiClient.get(
      '/chronicle/relationships/$instanceId/$characterId/memories',
    );
    return CharacterMemories.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }

  /// Private one-on-one side-character thread.
  /// All places with anchored events/memories + the current-location cursor.
  static Future<LocationsData> getLocations(String instanceId) async {
    final response = await ApiClient.get('/chronicle/locations/$instanceId');
    return LocationsData.fromJson(Map<String, dynamic>.from(response as Map));
  }

  /// "What happened here before?" — one place's events and memories.
  static Future<LocationJournal> getLocationJournal(
    String instanceId,
    String locationEntityId,
  ) async {
    final response = await ApiClient.get(
      '/chronicle/locations/$instanceId/$locationEntityId',
    );
    return LocationJournal.fromJson(Map<String, dynamic>.from(response as Map));
  }

  /// Switch the active reality/branch for an instance. Subsequent turns and
  /// retrieval scope to this timeline's ancestry server-side.
  static Future<void> setActiveTimeline(
    String instanceId,
    String timelineId,
  ) async {
    await ApiClient.put(
      '/chronicle/calendar/$instanceId/timeline/active',
      body: {'timeline_id': timelineId},
    );
  }

  /// Rewind a playthrough to [sequence]: removes that turn and everything after,
  /// rolling back state, memories, and summaries on the server.
  static Future<void> rewind(String instanceId, int sequence) async {
    await ApiClient.post(
      '/chronicle/rewind/$instanceId',
      body: {'sequence': sequence},
    )
    // A deep rewind can take longer than an ordinary REST request. This is
    // a client-side reconciliation boundary only: the server keeps its
    // shared operation lock and the cubit reloads authoritative state if
    // the reply is lost.
    .timeout(const Duration(minutes: 2));
  }

  /// Edit a character/protagonist card. Removed facts trigger memory
  /// supersession server-side so stale memories can't resurface.
  static Future<CharacterProfile> editCharacter(
    String characterId,
    Map<String, dynamic> updates,
  ) async {
    final response = await ApiClient.put(
      '/chronicle/character/$characterId',
      body: updates,
    );
    return CharacterProfile.fromJson(
      Map<String, dynamic>.from(response['character'] as Map),
    );
  }

  /// Player-driven correction / promote surface: track a character visible in
  /// the prose who never became a codex card ("Track this character"), or
  /// assert a typed kinship tie the narrator established but the graph missed
  /// ("This person is my sister"). Server mints/updates the card via the same
  /// delta fold the turn pipeline uses, promotes any scene-participant / kinship
  /// stub entity, writes the typed edge (creating a stub for a still-uncarded
  /// endpoint), and ledgers the synthetic delta on the latest event so a rewind
  /// replays it. Returns the canonicalized card + the asserted relation (if any).
  static Future<({CharacterProfile character, Map<String, dynamic>? relation})>
  trackEntity(
    String instanceId, {
    required String name,
    String? role,
    String? appearance,
    String? persona,
    String? relationKind,
    String? relationLabel,
    String? relationTo,
  }) async {
    final response = await ApiClient.post(
      '/chronicle/track/$instanceId',
      body: {
        'name': name,
        if (role != null && role.isNotEmpty) 'role': role,
        if (appearance != null && appearance.isNotEmpty)
          'appearance': appearance,
        if (persona != null && persona.isNotEmpty) 'persona': persona,
        if (relationKind != null && relationKind.isNotEmpty)
          'relation_kind': relationKind,
        if (relationLabel != null && relationLabel.isNotEmpty)
          'relation_label': relationLabel,
        if (relationTo != null && relationTo.isNotEmpty)
          'relation_to': relationTo,
      },
    );
    final character = CharacterProfile.fromJson(
      Map<String, dynamic>.from(response['character'] as Map),
    );
    final relation = response['relation_asserted'] is Map
        ? Map<String, dynamic>.from(response['relation_asserted'] as Map)
        : null;
    return (character: character, relation: relation);
  }

  /// GM onboarding: set the player's own character as this instance's locked
  /// protagonist (first play).
  static Future<void> setProtagonist(
    String instanceId, {
    String? name,
    String? identity,
    String? reuseFromInstanceId,
  }) async {
    await ApiClient.post(
      '/instances/$instanceId/protagonist',
      body: {
        if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
        if (identity != null && identity.isNotEmpty) 'identity': identity,
        if (reuseFromInstanceId != null && reuseFromInstanceId.isNotEmpty)
          'reuse_from_instance_id': reuseFromInstanceId,
      },
    );
  }

  static Future<List<ReusableProtagonist>> getReusableProtagonists(
    String instanceId,
  ) async {
    final response = await ApiClient.get(
      '/instances/$instanceId/reusable-protagonists',
    );
    final rows = (response['protagonists'] as List?) ?? const [];
    return rows
        .map(
          (row) => ReusableProtagonist.fromJson(
            Map<String, dynamic>.from(row as Map),
          ),
        )
        .where((row) => row.sourceInstanceId.isNotEmpty && row.name.isNotEmpty)
        .toList();
  }

  /// Update in-chat session settings (POV, chat mode, reply length, story
  /// language) for an instance. Older servers answer with none of the language
  /// fields; [SettingsUpdateResult] then carries nulls and `false`.
  static Future<SettingsUpdateResult> updateSettings(
    String instanceId, {
    String? narrationPov,
    String? mode,
    String? messageLength,
    String? narrativeStyleOverride,
    String? narrationTone,
    String? focusCharacterId,
    String? personaId,
    String? replyLanguage,
    bool clearFocusCharacter = false,
    bool clearNarrativeStyleOverride = false,
    bool clearPersona = false,
  }) async {
    final response = await ApiClient.patch(
      '/instances/$instanceId/settings',
      body: {
        if (narrationPov != null) 'narration_pov': narrationPov,
        if (mode != null) 'mode': mode,
        if (messageLength != null) 'message_length': messageLength,
        if (narrativeStyleOverride != null)
          'narrative_style_override': narrativeStyleOverride,
        if (clearNarrativeStyleOverride) 'narrative_style_override': null,
        if (narrationTone != null) 'narration_tone': narrationTone,
        if (focusCharacterId != null) 'focus_character_id': focusCharacterId,
        if (clearFocusCharacter) 'focus_character_id': null,
        if (personaId != null) 'persona_id': personaId,
        if (clearPersona) 'persona_id': null,
        if (replyLanguage != null) 'reply_language': replyLanguage,
      },
    );
    return SettingsUpdateResult.fromJson(response);
  }
}

/// What `PATCH /instances/:id/settings` says back about the story's language.
class SettingsUpdateResult {
  /// True when the server rewrote the opening in the new language, so the
  /// transcript on the phone is stale.
  final bool openingChanged;
  final String? replyLanguage;
  final List<StoryLanguage>? replyLanguages;

  const SettingsUpdateResult({
    this.openingChanged = false,
    this.replyLanguage,
    this.replyLanguages,
  });

  factory SettingsUpdateResult.fromJson(Object? json) {
    if (json is! Map) return const SettingsUpdateResult();
    final lang = json['reply_language'];
    return SettingsUpdateResult(
      openingChanged: json['opening_changed'] == true,
      replyLanguage: lang is String && lang.trim().isNotEmpty
          ? lang.trim().toLowerCase()
          : null,
      replyLanguages: json['reply_languages'] is List
          ? StoryLanguage.parseList(json['reply_languages'])
          : null,
    );
  }
}

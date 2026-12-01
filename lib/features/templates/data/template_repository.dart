import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/auth/auth_service.dart';
import '../../../core/l10n/app_language.dart';
import '../../../core/network/api_client.dart';
import '../../../core/telemetry/telemetry_vocabulary.dart';
import '../../../shared/models/world_template.dart';

class TemplateRepository {
  static final Map<String, Map<String, dynamic>> _listCache = {};
  static final Map<String, WorldTemplate> _templateCache = {};
  static int _cacheEpoch = AuthService.sessionEpoch.value;
  // The server writes world text in the App language, so a change drops both caches.
  static String _cacheLanguage = appLanguage.locale.languageCode;

  static void invalidate() {
    _cacheEpoch = AuthService.sessionEpoch.value;
    _cacheLanguage = appLanguage.locale.languageCode;
    _listCache.clear();
    _templateCache.clear();
    listPublishedOverride = null;
  }

  static void _syncSessionCache() {
    final epoch = AuthService.sessionEpoch.value;
    final language = appLanguage.locale.languageCode;
    if (_cacheEpoch == epoch && _cacheLanguage == language) return;
    _cacheEpoch = epoch;
    _cacheLanguage = language;
    _listCache.clear();
    _templateCache.clear();
  }

  static String buildPublishedPath({
    int page = 1,
    int limit = 20,
    String? search,
    String? genre,
    String? kind,
    Iterable<String>? styles,
    String? sort,
  }) {
    final queryParameters = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    if (search != null && search.trim().isNotEmpty) {
      queryParameters['search'] = search.trim();
    }
    if (genre != null && genre.isNotEmpty) {
      queryParameters['genre'] = genre;
    }
    if (kind != null && kind.isNotEmpty) {
      queryParameters['kind'] = kind;
    }
    if (styles != null && styles.isNotEmpty) {
      final sortedStyles = styles.toList()..sort();
      queryParameters['styles'] = sortedStyles.join(',');
    }
    if (sort != null && sort.isNotEmpty) {
      queryParameters['sort'] = sort;
    }
    return Uri(path: '/templates', queryParameters: queryParameters).toString();
  }

  @visibleForTesting
  static Future<Map<String, dynamic>> Function({
    int page,
    int limit,
    String? search,
    String? genre,
    String? kind,
    Iterable<String>? styles,
    String? sort,
    bool forceRefresh,
  })?
  listPublishedOverride;

  @visibleForTesting
  static bool isPathCached(String path) => _listCache.containsKey(path);

  @visibleForTesting
  static Map<String, dynamic>? getCached(String path) => _listCache[path];

  @visibleForTesting
  static void setCached(String path, Map<String, dynamic> data) =>
      _listCache[path] = data;

  static Future<Map<String, dynamic>> listPublished({
    int page = 1,
    int limit = 20,
    String? search,
    String? genre,
    String? kind,
    Iterable<String>? styles,
    String? sort,
    bool forceRefresh = false,
  }) async {
    if (listPublishedOverride != null) {
      return listPublishedOverride!(
        page: page,
        limit: limit,
        search: search,
        genre: genre,
        kind: kind,
        styles: styles,
        sort: sort,
        forceRefresh: forceRefresh,
      );
    }
    _syncSessionCache();
    final path = buildPublishedPath(
      page: page,
      limit: limit,
      search: search,
      genre: genre,
      kind: kind,
      styles: styles,
      sort: sort,
    );
    final cached = _listCache[path];
    if (!forceRefresh && cached != null) {
      _fetchPublished(path).ignore();
      return cached;
    }
    return _fetchPublished(path);
  }

  static Future<Map<String, dynamic>> _fetchPublished(String path) async {
    _syncSessionCache();
    final response = await ApiClient.get(path);
    final templates = (response['templates'] as List)
        .map((e) => WorldTemplate.fromJson(e))
        .toList();
    final result = {'templates': templates, 'total': response['total']};
    _listCache[path] = result;
    for (final template in templates) {
      _templateCache[template.id] = template;
    }
    return result;
  }

  /// The world the server picked for a brand-new player, or null when there
  /// is none or it could not be reached. Never throws: this runs while the
  /// player waits at the end of onboarding, and the caller's fallback is
  /// Explore, so a failure here must read as "no starter", not as an error.
  static Future<WorldTemplate?> starter({
    Duration timeout = const Duration(seconds: 6),
  }) async {
    try {
      final response = await ApiClient.get(
        '/templates/starter',
      ).timeout(timeout);
      final raw = response is Map ? response['template'] : null;
      if (raw is! Map) return null;
      final template = WorldTemplate.fromJson(Map<String, dynamic>.from(raw));
      return template.id.isEmpty ? null : template;
    } catch (_) {
      return null;
    }
  }

  @visibleForTesting
  static Future<dynamic> Function(String path)? starterChoicesFetch;

  /// Up to [count] starter worlds for the pick step, skipping [exclude] (the
  /// ones already shown). Never throws: any failure or bad payload is `[]`,
  /// and an item without a valid id is dropped.
  static Future<List<WorldTemplate>> starterChoices({
    int count = 4,
    List<String> exclude = const [],
    Duration timeout = const Duration(seconds: 6),
  }) async {
    try {
      final query = <String, String>{'count': '$count'};
      if (exclude.isNotEmpty) query['exclude'] = exclude.join(',');
      final path = Uri(
        path: '/templates/starter-choices',
        queryParameters: query,
      ).toString();
      final response = await (starterChoicesFetch ?? ApiClient.get)(
        path,
      ).timeout(timeout);
      final raw = response is Map ? response['templates'] : null;
      if (raw is! List) return const [];
      final out = <WorldTemplate>[];
      for (final item in raw) {
        if (item is! Map) continue;
        try {
          final t = WorldTemplate.fromJson(Map<String, dynamic>.from(item));
          if (isWorldId(t.id)) out.add(t);
        } catch (_) {
          // One malformed card must not cost the player the rest.
        }
      }
      return out;
    } catch (_) {
      return const [];
    }
  }

  static Future<WorldTemplate> getById(
    String id, {
    bool forceRefresh = false,
  }) async {
    _syncSessionCache();
    final cached = _templateCache[id];
    if (!forceRefresh && cached != null) {
      _fetchById(id).ignore();
      return cached;
    }
    return _fetchById(id);
  }

  static Future<WorldTemplate> _fetchById(String id) async {
    _syncSessionCache();
    final response = await ApiClient.get('/templates/$id');
    final template = WorldTemplate.fromJson(response);
    _templateCache[id] = template;
    return template;
  }
}

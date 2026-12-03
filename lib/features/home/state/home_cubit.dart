import 'dart:async';

import '../../../core/telemetry/telemetry.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/storage/local_db.dart';
import '../../../shared/models/world_instance.dart';
import '../data/home_repository.dart';
import '../domain/realm_group.dart';
import '../../../core/errors/user_message.dart';
import '../../../core/l10n/app_language.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/network/api_client.dart';

class HomeState extends Equatable {
  final List<WorldInstance> instances;
  final List<RealmGroup> realms;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final int total;
  final int page;
  final String? error;

  /// The load was refused for want of a sign-in. Read off the status, not the
  /// message: the server words that refusal for the player and may reword it.
  final bool needsSignIn;

  const HomeState({
    this.instances = const [],
    this.realms = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = false,
    this.total = 0,
    this.page = 1,
    this.error,
    this.needsSignIn = false,
  });

  HomeState copyWith({
    List<WorldInstance>? instances,
    List<RealmGroup>? realms,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    int? total,
    int? page,
    String? error,
    bool? needsSignIn,
  }) {
    return HomeState(
      instances: instances ?? this.instances,
      realms: realms ?? this.realms,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      total: total ?? this.total,
      page: page ?? this.page,
      error: error,
      // Like `error`, cleared by any update that does not restate it.
      needsSignIn: needsSignIn ?? false,
    );
  }

  @override
  List<Object?> get props => [
    instances,
    realms,
    isLoading,
    isLoadingMore,
    hasMore,
    total,
    page,
    error,
    needsSignIn,
  ];
}

class HomeCubit extends Cubit<HomeState> {
  late final StreamSubscription<RealmChange> _realmChangeSub;
  String _search = '';

  /// Fires when the App language changes; a test passes its own.
  final Listenable _languageChanges;

  HomeCubit({Listenable? languageChanges})
    : _languageChanges = languageChanges ?? appLanguage,
      super(const HomeState()) {
    _realmChangeSub = HomeRepository.realmChanges.listen(_onRealmChange);
    _languageChanges.addListener(_onLanguageChanged);
  }

  /// Realm titles come from the server in the App language, and this tab
  /// stays mounted while the player changes it.
  void _onLanguageChanged() {
    if (!isClosed) unawaited(loadInstances(silent: true));
  }

  void _onRealmChange(RealmChange change) {
    if (isClosed) return;
    switch (change.kind) {
      case RealmChangeKind.created:
        unawaited(loadInstances(silent: true));
        break;
      case RealmChangeKind.updated:
        unawaited(loadInstances(silent: true));
        break;
      case RealmChangeKind.removed:
        unawaited(loadInstances(silent: true));
        break;
    }
  }

  Future<void> loadInstances({
    bool silent = false,
    bool forceRefresh = false,
    String? search,
  }) async {
    _search = search ?? _search;
    if (!silent) emit(state.copyWith(isLoading: true, error: null));
    try {
      final result = await HomeRepository.getRealmPage(search: _search);
      final filteredRealms = result.realms
          .where((r) => r.template?['kind'] != 'group')
          .toList();

      emit(
        state.copyWith(
          realms: filteredRealms,
          isLoading: false,
          page: result.page,
          total: result.total,
          hasMore: result.hasMore,
        ),
      );
    } catch (e) {
      if (!silent) {
        emit(
          state.copyWith(
            isLoading: false,
            needsSignIn: e is ApiException && e.statusCode == 401,
            error: userFacingError(e, fallback: appL10n().homeLoadRealmsError),
          ),
        );
      }
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;
    emit(state.copyWith(isLoadingMore: true));
    try {
      final result = await HomeRepository.getRealmPage(
        page: state.page + 1,
        search: _search,
      );
      final filteredNext = result.realms.where((r) => r.template?['kind'] != 'group');
      final known = state.realms.map((realm) => realm.templateId).toSet();
      emit(
        state.copyWith(
          realms: [
            ...state.realms,
            ...filteredNext.where((realm) => known.add(realm.templateId)),
          ],
          isLoadingMore: false,
          page: result.page,
          total: result.total,
          hasMore: result.hasMore,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoadingMore: false,
          error: userFacingError(e, fallback: appL10n().homeLoadMoreRealmsError),
        ),
      );
    }
  }

  Future<WorldInstance?> createInstance(String templateId) async {
    try {
      final instance = await HomeRepository.createInstance(templateId);
      return instance;
    } catch (e) {
      emit(
        state.copyWith(
          error: userFacingError(e, fallback: appL10n().homeOpenRealmError),
        ),
      );
      return null;
    }
  }

  Future<void> archiveInstance(String instanceId) async {
    final before = state.instances;
    emit(
      state.copyWith(
        instances: before.where((i) => i.id != instanceId).toList(),
        error: null,
      ),
    );
    try {
      await HomeRepository.archiveInstance(instanceId);
    } catch (e) {
      emit(
        state.copyWith(
          instances: before,
          error: userFacingError(e, fallback: appL10n().homeArchiveRealmError),
        ),
      );
    }
  }

  Future<void> deleteInstance(String instanceId) async {
    final before = state.instances;
    emit(
      state.copyWith(
        instances: before.where((i) => i.id != instanceId).toList(),
        error: null,
      ),
    );
    try {
      await HomeRepository.deleteInstance(instanceId);
      Telemetry.instance.track('library_action', {'action': 'story_deleted'});
      await LocalDb.clearInstanceCache(instanceId);
    } catch (e) {
      emit(
        state.copyWith(
          instances: before,
          error: userFacingError(e, fallback: appL10n().homeDeleteRealmError),
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    _languageChanges.removeListener(_onLanguageChanged);
    await _realmChangeSub.cancel();
    return super.close();
  }
}

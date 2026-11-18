import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../network/api_client.dart';
import 'play_updates.dart';
import 'release_info.dart';
import 'update_store.dart';

/// What the update UI shows. One of:
/// - [UpdateIdle]: nothing.
/// - [UpdateSheet]: the "Update now / Later" sheet, with the notes.
/// - [UpdateBlocked]: the must-update screen, no way past it.
/// - [UpdateDownloading]: a flexible download is running; the player plays on.
/// - [UpdateReadyToRestart]: the "Update ready" notice with a Restart action.
sealed class UpdateState extends Equatable {
  const UpdateState();
  @override
  List<Object?> get props => const [];
}

class UpdateIdle extends UpdateState {
  const UpdateIdle();
}

class UpdateSheet extends UpdateState {
  final ReleaseInfo info;
  const UpdateSheet(this.info);
  @override
  List<Object?> get props => [info];
}

class UpdateBlocked extends UpdateState {
  final ReleaseInfo info;
  const UpdateBlocked(this.info);
  @override
  List<Object?> get props => [info];
}

class UpdateDownloading extends UpdateState {
  const UpdateDownloading();
}

class UpdateReadyToRestart extends UpdateState {
  const UpdateReadyToRestart();
}

/// What asked for a check.
enum UpdateTrigger { start, signIn, resume, push, screenChange }

/// The update nudge. Play decides whether an update is really available to
/// this phone; our server adds the words and the minimum build.
///
/// Compared by build number (never the version string):
/// - build below `min_build` -> [UpdateBlocked], even when Play says none;
/// - build below `latest_build` and Play reports one -> [UpdateSheet];
/// - anything else, and any error or a timeout -> [UpdateIdle].
///
/// The sheet shows at most once per app start (a push tap is the exception:
/// the player asked), is put off for 3 days by "Later" (per build), and waits
/// while [canInterrupt] says no. The UI sets [canInterrupt] to false during a
/// streaming turn or on a duel/scene screen, and calls [interruptionEnded]
/// when that stops being true so a waiting sheet can appear.
class UpdateCubit extends Cubit<UpdateState> {
  UpdateCubit({
    PlayUpdates? play,
    UpdateStore? store,
    Future<dynamic> Function(String path)? fetch,
    Future<int?> Function()? currentBuild,
    Future<bool> Function(String url)? openUrl,
    DateTime Function()? now,
    this.timeout = const Duration(seconds: 8),
  }) : _play = play ?? createPlayUpdates(),
       _store = store ?? const SecureUpdateStore(),
       _fetch = fetch ?? ApiClient.get,
       _currentBuild = currentBuild ?? _packageBuild,
       _openUrl = openUrl ?? _launch,
       _now = now ?? DateTime.now,
       super(const UpdateIdle());

  /// The app's own instance, provided at the app root.
  static final UpdateCubit instance = UpdateCubit();

  static const laterFor = Duration(days: 3);
  static const resumeAfter = Duration(hours: 6);

  final PlayUpdates _play;
  final UpdateStore _store;
  final Future<dynamic> Function(String path) _fetch;
  final Future<int?> Function() _currentBuild;
  final Future<bool> Function(String url) _openUrl;
  final DateTime Function() _now;
  final Duration timeout;

  /// Set by the UI: false while a turn is streaming or on a duel/scene screen.
  /// Default true.
  bool Function() canInterrupt = () => true;

  bool _sheetShownThisStart = false;
  bool _checking = false;
  bool _deferred = false;
  DateTime? _backgroundedAt;
  StreamSubscription<void>? _downloadSub;

  /// Runs one check. Safe to call from anywhere, any number of times: it does
  /// nothing while another check runs or an update is already in progress.
  Future<void> check(UpdateTrigger trigger) async {
    if (_checking || isClosed) return;
    if (state is! UpdateIdle) return;
    _checking = true;
    try {
      // The limit is on the network call only (see [_decide]): wrapping the
      // whole decision threw away answers that arrived in time but were then
      // slowed by local reads on a cold start, so the sheet never showed.
      final next = await _decide(trigger);
      if (isClosed) return;
      if (next is UpdateSheet) _sheetShownThisStart = true;
      if (next is! UpdateIdle) emit(next);
    } catch (_) {
      // Any error means no nudge.
    } finally {
      _checking = false;
    }
  }

  Future<UpdateState> _decide(UpdateTrigger trigger) async {
    final info = ReleaseInfo.tryParse(
      await _fetch('/app/release').timeout(timeout),
    );
    if (info == null) return const UpdateIdle();
    final build = await _currentBuild();
    if (build == null) return const UpdateIdle();

    // The one place the server alone decides, whatever Play says.
    if (info.minBuild > 0 && build < info.minBuild) return UpdateBlocked(info);

    if (build >= info.latestBuild) return const UpdateIdle();

    final asked = trigger == UpdateTrigger.push;
    if (!asked) {
      if (_sheetShownThisStart) return const UpdateIdle();
      final d = await _store.readDismissal();
      if (d != null &&
          d.build == info.latestBuild &&
          _now().difference(d.at) < laterFor) {
        return const UpdateIdle();
      }
    }

    if (!await _play.checkForUpdate()) return const UpdateIdle();

    if (!canInterrupt()) {
      _deferred = true;
      return const UpdateIdle();
    }
    _deferred = false;
    return UpdateSheet(info);
  }

  /// The UI calls this when a streaming turn or a duel/scene screen ends (or
  /// on a screen change): a sheet that had to wait gets its chance.
  void interruptionEnded() {
    if (_deferred && canInterrupt()) {
      unawaited(check(UpdateTrigger.screenChange));
    }
  }

  /// Wire to the app lifecycle. A return after 6 or more hours away checks
  /// again.
  void onLifecycle(AppLifecycleState s) {
    if (s == AppLifecycleState.paused || s == AppLifecycleState.hidden) {
      _backgroundedAt ??= _now();
    } else if (s == AppLifecycleState.resumed) {
      final since = _backgroundedAt;
      _backgroundedAt = null;
      if (since != null && _now().difference(since) >= resumeAfter) {
        unawaited(check(UpdateTrigger.resume));
      }
    }
  }

  /// "Update now" on the sheet: a flexible update, the player plays on.
  /// Falls back to the store page if Play cannot start it.
  Future<void> updateNow() async {
    final s = state;
    if (s is! UpdateSheet) return;
    emit(const UpdateDownloading());
    await _downloadSub?.cancel();
    _downloadSub = _play.downloaded.listen((_) {
      if (!isClosed && state is UpdateDownloading) {
        emit(const UpdateReadyToRestart());
      }
    });
    FlexibleStart result;
    try {
      result = await _play.startFlexible();
    } catch (_) {
      result = FlexibleStart.failed;
    }
    if (isClosed) return;
    switch (result) {
      case FlexibleStart.started:
        break;
      case FlexibleStart.denied:
        await _downloadSub?.cancel();
        emit(const UpdateIdle());
      case FlexibleStart.failed:
        await _downloadSub?.cancel();
        emit(const UpdateIdle());
        unawaited(_openUrl(s.info.storeUrl));
    }
  }

  /// "Later" on the sheet: remembered for 3 days, for this build.
  Future<void> later() async {
    final s = state;
    if (s is! UpdateSheet) return;
    emit(const UpdateIdle());
    await _store.writeDismissal(UpdateDismissal(s.info.latestBuild, _now()));
  }

  /// "Restart" on the "Update ready" notice.
  Future<void> restart() async {
    if (state is! UpdateReadyToRestart) return;
    try {
      await _play.completeFlexible();
    } catch (_) {}
    if (!isClosed) emit(const UpdateIdle());
  }

  /// "Update" on the blocked screen. Play's immediate update when Play has one,
  /// otherwise the store page. The state stays [UpdateBlocked] throughout: the
  /// screen has no way past it, and the app restarts when the update lands.
  /// Returns false when neither could be started.
  Future<bool> openStore() async {
    final s = state;
    if (s is! UpdateBlocked) return false;
    try {
      if (await _play.checkForUpdate() && await _play.performImmediate()) {
        return true;
      }
    } catch (_) {}
    try {
      return await _openUrl(s.info.storeUrl);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> close() async {
    await _downloadSub?.cancel();
    return super.close();
  }

  static Future<int?> _packageBuild() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return int.tryParse(info.buildNumber);
    } catch (_) {
      return null;
    }
  }

  static Future<bool> _launch(String url) async {
    try {
      return await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      return false;
    }
  }
}

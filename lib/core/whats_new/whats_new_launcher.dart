import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../network/api_client.dart';
import '../update/update_cubit.dart';
import 'release_note.dart';
import 'whats_new_cubit.dart';
import 'whats_new_store.dart';

sealed class WhatsNewHostState extends Equatable {
  const WhatsNewHostState();
  @override
  List<Object?> get props => const [];
}

class WhatsNewHostIdle extends WhatsNewHostState {
  const WhatsNewHostIdle();
}

/// The once-per-build sheet: show [note] (title, the first three items, "See
/// everything" and "Got it"). The build is already marked seen.
class WhatsNewSheet extends WhatsNewHostState {
  final ReleaseNote note;
  const WhatsNewSheet(this.note);
  @override
  List<Object?> get props => [note];
}

/// Decides, at app start only, whether to show the "What's new" sheet.
///
/// All of these must hold: the app's own build has a published note; this
/// build was not seen; this install had a lower build before (a fresh install
/// is not "after updating"); no update sheet or must-update screen is up; and
/// [canInterrupt] allows it. A note published after the player is already on
/// the build never comes here: it arrives as the row.
class WhatsNewLauncher extends Cubit<WhatsNewHostState> {
  WhatsNewLauncher({
    WhatsNewStore? store,
    Future<dynamic> Function(String path)? fetch,
    Future<int?> Function()? currentBuild,
    UpdateState Function()? updateState,
    Future<void> Function()? settleUpdate,
    this.timeout = const Duration(seconds: 8),
  }) : _store = store ?? const SecureWhatsNewStore(),
       _fetch = fetch ?? ApiClient.get,
       _currentBuild = currentBuild ?? WhatsNewCubit.packageBuild,
       _updateState = updateState ?? (() => UpdateCubit.instance.state),
       _settleUpdate =
           settleUpdate ??
           (() => UpdateCubit.instance.check(UpdateTrigger.screenChange)),
       super(const WhatsNewHostIdle());

  /// The app's own instance, provided at the app root.
  static final WhatsNewLauncher instance = WhatsNewLauncher();

  final WhatsNewStore _store;
  final Future<dynamic> Function(String path) _fetch;
  final Future<int?> Function() _currentBuild;
  final UpdateState Function() _updateState;
  final Future<void> Function() _settleUpdate;
  final Duration timeout;

  /// Set by the UI, the same gate the update sheet uses: false on a story
  /// screen. Default true.
  bool Function() canInterrupt = () => true;

  /// Whether a sheet is up or still to come, so nothing else opens beside it.
  bool get isWaiting => _busy || _pending != null || state is WhatsNewSheet;

  bool _started = false;
  bool _busy = false;
  ReleaseNote? _pending;

  /// Once per app start. Safe to call again: later calls do nothing.
  Future<void> onStart() async {
    if (_started || isClosed) return;
    _started = true;
    try {
      final build = await _currentBuild();
      if (build == null) return;
      final memory = await _store.read();
      final previous = memory.lastRunBuild;
      if (previous == build) return;
      // A fresh install, or a downgrade, is not "after updating".
      if (previous == null || previous > build || memory.seen.contains(build)) {
        await _store.writeLastRun(build);
        return;
      }
      // The limit is on the network call only (see fetchReleaseNote). A
      // failure leaves the last-run build alone so the next start tries again.
      final note = await fetchReleaseNote(
        build,
        fetch: _fetch,
        timeout: timeout,
      );
      if (isClosed) return;
      if (note == null) {
        await _store.writeLastRun(build);
        return;
      }
      _pending = note;
      await _tryShow();
    } catch (_) {
      // Any error means no sheet.
    }
  }

  /// The UI calls this when a story screen ends (or on a screen change): a
  /// sheet that had to wait gets its chance.
  void interruptionEnded() {
    if (_pending != null && canInterrupt()) unawaited(_tryShow());
  }

  Future<void> _tryShow() async {
    final note = _pending;
    if (note == null || _busy || isClosed) return;
    if (!canInterrupt()) return;
    _busy = true;
    try {
      // Give the update sheet its chance first: it wins.
      try {
        await _settleUpdate();
      } catch (_) {}
      if (isClosed || _pending == null) return;
      if (!canInterrupt()) return;
      if (_updateState() is! UpdateIdle) {
        // The update comes first; this waits for the next start.
        _pending = null;
        return;
      }
      _pending = null;
      await _store.markSeen(note.build);
      await _store.writeLastRun(note.build);
      if (!isClosed) emit(WhatsNewSheet(note));
    } finally {
      _busy = false;
    }
  }

  /// "Got it", "See everything", or a swipe away.
  void dismiss() {
    if (state is! WhatsNewHostIdle) emit(const WhatsNewHostIdle());
  }
}

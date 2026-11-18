import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../network/api_client.dart';
import '../update/release_info.dart';
import '../update/update_cubit.dart';
import 'release_note.dart';

/// What the "What's new" page shows.
sealed class WhatsNewState extends Equatable {
  const WhatsNewState();
  @override
  List<Object?> get props => const [];
}

/// A skeleton, no spinner.
class WhatsNewLoading extends WhatsNewState {
  const WhatsNewLoading();
}

/// [behind]: this app's own build is below the note's, so the page offers
/// "Update to get this".
class WhatsNewReady extends WhatsNewState {
  final ReleaseNote note;
  final bool behind;
  const WhatsNewReady(this.note, {required this.behind});
  @override
  List<Object?> get props => [note, behind];
}

/// Not there, or could not be read: "This update note is no longer here."
class WhatsNewGone extends WhatsNewState {
  const WhatsNewGone();
}

/// What "Update to get this" did, so the page can answer.
enum UpdateToGetResult {
  /// The update sheet or the must-update screen took over.
  updateShown,

  /// Play had nothing; the store page was opened.
  storeOpened,

  /// Neither could be started.
  failed,
}

/// The page behind `/whats-new/:build`. One per page.
class WhatsNewCubit extends Cubit<WhatsNewState> {
  WhatsNewCubit({
    Future<dynamic> Function(String path)? fetch,
    Future<int?> Function()? currentBuild,
    Future<bool> Function(String url)? openUrl,
    UpdateCubit? update,
    this.timeout = const Duration(seconds: 8),
  }) : _fetch = fetch ?? ApiClient.get,
       _currentBuild = currentBuild ?? packageBuild,
       _openUrl = openUrl ?? launchStore,
       _update = update,
       super(const WhatsNewLoading());

  /// Play's page for the app, used only when `/app/release` cannot say.
  static const fallbackStoreUrl =
      'https://play.google.com/store/apps/details?id=com.everloreapp';

  final Future<dynamic> Function(String path) _fetch;
  final Future<int?> Function() _currentBuild;
  final Future<bool> Function(String url) _openUrl;
  final UpdateCubit? _update;
  final Duration timeout;

  UpdateCubit get _updates => _update ?? UpdateCubit.instance;

  Future<void> load(int build) async {
    if (!isClosed) emit(const WhatsNewLoading());
    try {
      final note = await fetchReleaseNote(
        build,
        fetch: _fetch,
        timeout: timeout,
      );
      if (isClosed) return;
      if (note == null) return emit(const WhatsNewGone());
      final own = await _currentBuild();
      if (isClosed) return;
      emit(WhatsNewReady(note, behind: own != null && own < note.build));
    } catch (_) {
      if (!isClosed) emit(const WhatsNewGone());
    }
  }

  /// "Update to get this". The player asked, so it runs the same check a
  /// push tap does (it bypasses "Later"); when Play has nothing it opens the
  /// store page instead.
  Future<UpdateToGetResult> updateToGet() async {
    final update = _updates;
    await update.check(UpdateTrigger.push);
    if (update.state is! UpdateIdle) return UpdateToGetResult.updateShown;
    var url = fallbackStoreUrl;
    try {
      final info = ReleaseInfo.tryParse(
        await _fetch('/app/release').timeout(timeout),
      );
      if (info != null) url = info.storeUrl;
    } catch (_) {}
    try {
      return await _openUrl(url)
          ? UpdateToGetResult.storeOpened
          : UpdateToGetResult.failed;
    } catch (_) {
      return UpdateToGetResult.failed;
    }
  }

  static Future<int?> packageBuild() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return int.tryParse(info.buildNumber);
    } catch (_) {
      return null;
    }
  }

  static Future<bool> launchStore(String url) async {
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

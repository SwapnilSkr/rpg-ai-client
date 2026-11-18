import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_update/in_app_update.dart';

/// How a flexible update that was asked for turned out.
enum FlexibleStart {
  /// The download is running; [PlayUpdates.downloaded] fires when it is done.
  started,

  /// The player said no in Play's own dialog.
  denied,

  /// Play could not start it.
  failed,
}

/// Play's answer to "is an update available for this install".
class PlayUpdateInfo {
  final bool available;

  /// The version code Play would install; null when Play gives none.
  final int? availableVersionCode;
  const PlayUpdateInfo({required this.available, this.availableVersionCode});
}

/// Play's in-app update side, behind a seam so tests need no plugin. Play, not
/// our server, decides whether an update reaches this phone.
abstract class PlayUpdates {
  /// What Play reports for this install. Not available for a sideloaded or
  /// debug build and for one not rolled out here yet. Throws on a plugin
  /// error; callers treat that as "no".
  Future<PlayUpdateInfo> checkForUpdate();

  Future<FlexibleStart> startFlexible();

  /// Fires once when a flexible download has finished and is ready to install.
  Stream<void> get downloaded;

  Future<void> completeFlexible();

  /// Play's full-screen update. True when it was started, false when the
  /// player backed out or it failed.
  Future<bool> performImmediate();
}

class RealPlayUpdates implements PlayUpdates {
  const RealPlayUpdates();

  @override
  Future<PlayUpdateInfo> checkForUpdate() async {
    final info = await InAppUpdate.checkForUpdate();
    return PlayUpdateInfo(
      available: info.updateAvailability == UpdateAvailability.updateAvailable,
      availableVersionCode: info.availableVersionCode,
    );
  }

  @override
  Future<FlexibleStart> startFlexible() async {
    final result = await InAppUpdate.startFlexibleUpdate();
    return switch (result) {
      AppUpdateResult.success => FlexibleStart.started,
      AppUpdateResult.userDeniedUpdate => FlexibleStart.denied,
      AppUpdateResult.inAppUpdateFailed => FlexibleStart.failed,
    };
  }

  @override
  Stream<void> get downloaded => InAppUpdate.installUpdateListener
      .where((s) => s == InstallStatus.downloaded)
      .map((_) {});

  @override
  Future<void> completeFlexible() => InAppUpdate.completeFlexibleUpdate();

  @override
  Future<bool> performImmediate() async =>
      await InAppUpdate.performImmediateUpdate() == AppUpdateResult.success;
}

/// A scripted Play, for tests and for the debug override.
class FakePlayUpdates implements PlayUpdates {
  FakePlayUpdates({
    this.available = true,
    this.flexible = FlexibleStart.started,
    this.immediateOk = true,
    this.downloadDelay = const Duration(seconds: 2),
    this.checkError = false,
    this.versionCode = 18,
  });

  bool available;

  /// The version code the fake reports; null means Play gives none.
  int? versionCode;
  FlexibleStart flexible;
  bool immediateOk;

  /// How long a fake flexible download takes before it reports done.
  Duration downloadDelay;
  bool checkError;

  int checks = 0;
  int flexibleStarts = 0;
  int completes = 0;
  int immediates = 0;
  final _downloaded = StreamController<void>.broadcast();

  /// Test hook: report the download finished.
  void finishDownload() => _downloaded.add(null);

  @override
  Future<PlayUpdateInfo> checkForUpdate() async {
    checks++;
    if (checkError) throw StateError('play unavailable');
    return PlayUpdateInfo(
      available: available,
      availableVersionCode: versionCode,
    );
  }

  @override
  Future<FlexibleStart> startFlexible() async {
    flexibleStarts++;
    if (flexible == FlexibleStart.started && downloadDelay > Duration.zero) {
      Timer(downloadDelay, finishDownload);
    }
    return flexible;
  }

  @override
  Stream<void> get downloaded => _downloaded.stream;

  @override
  Future<void> completeFlexible() async => completes++;

  @override
  Future<bool> performImmediate() async {
    immediates++;
    return immediateOk;
  }
}

/// The gateway the app uses. `--dart-define=UPDATE_FAKE=available|none` swaps
/// in the fake so the sheet and the blocked screen can be driven off Play; it
/// is honoured in debug and profile only and ignored in a release build, so a
/// shipped app can never be told what Play said.
PlayUpdates createPlayUpdates({
  bool release = kReleaseMode,
  String fake = const String.fromEnvironment('UPDATE_FAKE'),
}) {
  if (!release) {
    if (fake == 'available') return FakePlayUpdates(available: true);
    if (fake == 'none') return FakePlayUpdates(available: false);
  }
  return const RealPlayUpdates();
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app_routes.dart';
import '../release_info.dart';
import '../update_cubit.dart';
import 'must_update_screen.dart';
import 'update_ready_notice.dart';
import 'update_sheet.dart';

/// Wraps the app to present update UI:
/// - on [UpdateSheet]: shows the update bottom sheet once through the root navigator;
/// - on [UpdateBlocked]: draws the must-update screen over everything;
/// - on [UpdateReadyToRestart]: presents the "Update ready" notice at the bottom;
/// - on [UpdateIdle] / [UpdateDownloading]: displays nothing extra.
class UpdateHost extends StatefulWidget {
  final Widget child;
  final UpdateCubit? cubit;
  final GlobalKey<NavigatorState>? navigatorKey;

  const UpdateHost({
    super.key,
    required this.child,
    this.cubit,
    this.navigatorKey,
  });

  @override
  State<UpdateHost> createState() => _UpdateHostState();
}

class _UpdateHostState extends State<UpdateHost> {
  bool _sheetShowing = false;

  UpdateCubit get _cubit => widget.cubit ?? context.read<UpdateCubit>();

  BuildContext? _getNavContext(BuildContext context) {
    final navKey = widget.navigatorKey;
    if (navKey?.currentState?.overlay?.context != null) {
      return navKey!.currentState!.overlay!.context;
    }
    if (navKey?.currentContext != null) {
      return navKey!.currentContext;
    }
    final localNav = Navigator.maybeOf(context);
    if (localNav?.overlay?.context != null) {
      return localNav!.overlay!.context;
    }
    if (localNav != null) {
      return localNav.context;
    }
    try {
      final rootNavState = router.routerDelegate.navigatorKey.currentState;
      if (rootNavState?.overlay?.context != null) {
        return rootNavState!.overlay!.context;
      }
      return router.routerDelegate.navigatorKey.currentContext;
    } catch (_) {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = _cubit.state;
      if (state is UpdateSheet) {
        _showSheet(state.info);
      }
    });
  }

  void _onStateChanged(UpdateState state) {
    if (state is UpdateBlocked && _sheetShowing) {
      final navContext = _getNavContext(context);
      if (navContext != null) {
        Navigator.maybeOf(navContext)?.pop();
      }
    } else if (state is UpdateSheet) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showSheet(state.info);
      });
    }
  }

  /// The player closed the "Update ready" bar; it stays closed this session.
  bool _noticeClosed = false;

  Future<void> _showSheet(ReleaseInfo info) async {
    if (_sheetShowing || !mounted) return;
    final navContext = _getNavContext(context);
    if (navContext == null || !navContext.mounted) return;
    _sheetShowing = true;
    try {
      await showUpdateSheet(
        context: navContext,
        info: info,
        cubit: _cubit,
      );
    } finally {
      if (mounted) {
        setState(() {
          _sheetShowing = false;
        });
      } else {
        _sheetShowing = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = _cubit;
    return BlocConsumer<UpdateCubit, UpdateState>(
      bloc: cubit,
      listenWhen: (prev, curr) => curr != prev,
      listener: (context, state) => _onStateChanged(state),
      builder: (context, state) {
        return Stack(
          fit: StackFit.expand,
          children: [
            widget.child,
            if (state is UpdateReadyToRestart && !_noticeClosed)
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: UpdateReadyNotice(
                  cubit: cubit,
                  onClose: () => setState(() => _noticeClosed = true),
                ),
              ),
            if (state is UpdateBlocked)
              Positioned.fill(
                child: MustUpdateScreen(
                  info: state.info,
                  cubit: cubit,
                ),
              ),
          ],
        );
      },
    );
  }
}

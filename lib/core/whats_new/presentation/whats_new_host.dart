import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app_routes.dart';
import '../release_note.dart';
import '../whats_new_launcher.dart';
import 'whats_new_sheet.dart';

/// Wraps the app to present the once-per-build "What's new" bottom sheet
/// through the root navigator when [WhatsNewSheet] is emitted by [WhatsNewLauncher].
class WhatsNewHost extends StatefulWidget {
  final Widget child;
  final WhatsNewLauncher? launcher;
  final GlobalKey<NavigatorState>? navigatorKey;

  const WhatsNewHost({
    super.key,
    required this.child,
    this.launcher,
    this.navigatorKey,
  });

  @override
  State<WhatsNewHost> createState() => _WhatsNewHostState();
}

class _WhatsNewHostState extends State<WhatsNewHost> {
  bool _sheetShowing = false;

  WhatsNewLauncher get _launcher =>
      widget.launcher ?? context.read<WhatsNewLauncher>();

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
      final state = _launcher.state;
      if (state is WhatsNewSheet) {
        _showSheet(state.note);
      }
    });
  }

  Future<void> _showSheet(ReleaseNote note) async {
    if (_sheetShowing || !mounted) return;
    final navContext = _getNavContext(context);
    if (navContext == null || !navContext.mounted) return;
    _sheetShowing = true;
    try {
      await showWhatsNewSheet(
        context: navContext,
        note: note,
        launcher: _launcher,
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
    final launcher = _launcher;
    return BlocListener<WhatsNewLauncher, WhatsNewHostState>(
      bloc: launcher,
      listenWhen: (prev, curr) => curr != prev,
      listener: (context, state) {
        if (state is WhatsNewSheet) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _showSheet(state.note);
          });
        }
      },
      child: widget.child,
    );
  }
}

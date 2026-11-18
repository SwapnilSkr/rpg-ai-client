import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'whats_new_cubit.dart';

/// Placeholder for `/whats-new/:build`; the UI agent replaces the body. It
/// owns a [WhatsNewCubit] and loads [releaseBuild]; read [WhatsNewState] and call
/// `updateToGet()` for the "Update to get this" button.
class WhatsNewPage extends StatelessWidget {
  final int releaseBuild;
  const WhatsNewPage({super.key, required this.releaseBuild});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => WhatsNewCubit()..load(releaseBuild),
      child: Scaffold(
        body: BlocBuilder<WhatsNewCubit, WhatsNewState>(
          builder: (context, state) => Center(
            child: Text(switch (state) {
              WhatsNewLoading() => '',
              WhatsNewReady(:final note) => note.title,
              WhatsNewGone() => 'This update note is no longer here.',
            }),
          ),
        ),
      ),
    );
  }
}

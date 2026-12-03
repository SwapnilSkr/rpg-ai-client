import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/theme/nexus_theme.dart';
import '../../app_routes.dart';
import '../../shared/widgets/everlore_sheet.dart';
import '../../shared/widgets/settings_group.dart';
import 'app_language.dart';
import 'app_language_offer.dart';
import 'l10n.dart';

/// Wraps the app to open [AppLanguageOfferSheet] on the root navigator when
/// [AppLanguageOffer] says so.
class AppLanguageOfferHost extends StatelessWidget {
  final Widget child;
  final AppLanguageOffer? offer;
  final GlobalKey<NavigatorState>? navigatorKey;

  const AppLanguageOfferHost({
    super.key,
    required this.child,
    this.offer,
    this.navigatorKey,
  });

  Future<void> _show(AppLanguageOffer offer) async {
    final nav =
        (navigatorKey ?? router.routerDelegate.navigatorKey).currentState;
    final navContext = nav?.overlay?.context;
    if (navContext == null || !navContext.mounted) return;
    final code = await showEverloreSheet<String>(
      context: navContext,
      builder: (_) => AppLanguageOfferSheet(current: offer.current),
    );
    await offer.answer(code);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = offer ?? AppLanguageOffer.instance;
    return BlocListener<AppLanguageOffer, bool>(
      bloc: cubit,
      listener: (context, showing) {
        if (!showing) return;
        WidgetsBinding.instance.addPostFrameCallback((_) => _show(cubit));
      },
      child: child,
    );
  }
}

/// Every language the app has, alike and in the picker's own order, with only
/// the one in use marked. Nothing here knows which one the player might want.
class AppLanguageOfferSheet extends StatelessWidget {
  final String current;
  const AppLanguageOfferSheet({super.key, required this.current});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SheetFrame(
      onDismiss: () => Navigator.of(context).maybePop(),
      footer: SizedBox(
        width: double.infinity,
        height: 48,
        child: TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(
            foregroundColor: EverloreTheme.ash,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Text(
            l10n.whatsNewGotIt,
            style: EverloreTheme.ui(
              size: 14,
              weight: FontWeight.w600,
              color: EverloreTheme.ash,
            ),
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text(
            l10n.appLanguageOfferTitle,
            style: EverloreTheme.aiText.copyWith(
              fontSize: 22,
              color: EverloreTheme.parchment,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.appLanguageOfferBody,
            style: EverloreTheme.ui(
              size: 14,
              color: EverloreTheme.ash,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          SettingsGroup(
            children: [
              for (final code in kAppLanguageCodes)
                SettingsNavRow(
                  icon: code == current
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  label: kAppLanguageNames[code]!,
                  onTap: () => Navigator.of(context).pop(code),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

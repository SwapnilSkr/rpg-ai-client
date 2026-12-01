import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/nexus_theme.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/errors/user_message.dart';
import '../../../core/l10n/l10n.dart';
import '../../../shared/models/user.dart';
import '../../../shared/models/world_template.dart';
import '../../../shared/widgets/everlore_ring.dart';
import '../data/creator_repository.dart';
import 'forge_world_screen.dart';

/// Tier gate + optional fetch-by-id for deep links (`/my-worlds/:id/forge` without `extra`).
class ForgeWorldRoute extends StatelessWidget {
  final WorldTemplate? existing;
  final String? templateId;

  const ForgeWorldRoute({super.key, this.existing, this.templateId});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FutureBuilder<User?>(
      future: AuthService.resolveSessionUser(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: EverloreTheme.void1,
            body: Center(
              child: EverloreRing(size: 28),
            ),
          );
        }
        final user = snap.data;
        if (user == null) {
          return _gateScaffold(
            context,
            title: l10n.forgeRouteSignInTitle,
            body: l10n.forgeRouteSignInBody,
            buttonLabel: l10n.homeSignIn,
            onPressed: () => context.push('/auth'),
          );
        }
        if (!AuthService.canAccessForge(user)) {
          return _gateScaffold(
            context,
            title: l10n.forgeRouteUpgradeTitle,
            body: l10n.forgeRouteUpgradeBody,
            buttonLabel: l10n.groupChatBackLabel,
            onPressed: () => context.go('/my-worlds'),
          );
        }

        if (existing != null) {
          return ForgeWorldScreen(existing: existing);
        }

        final id = templateId?.trim();
        if (id == null || id.isEmpty) {
          return const ForgeWorldScreen();
        }

        return FutureBuilder<WorldTemplate>(
          future: CreatorRepository.getById(id),
          builder: (context, templateSnap) {
            if (templateSnap.connectionState == ConnectionState.waiting) {
              return Scaffold(
                backgroundColor: EverloreTheme.void1,
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const EverloreRing(size: 28),
                      const SizedBox(height: 14),
                      Text(
                        l10n.forgeRouteLoadingWorld,
                        style: const TextStyle(
                          color: EverloreTheme.ash,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            if (templateSnap.hasError) {
              return _gateScaffold(
                context,
                title: l10n.forgeRouteLoadErrorTitle,
                body: userFacingError(
                  templateSnap.error,
                  fallback: l10n.forgeRouteLoadErrorFallback,
                ),
                buttonLabel: l10n.groupChatBackLabel,
                onPressed: () => context.go('/my-worlds'),
              );
            }
            final t = templateSnap.data!;
            return ForgeWorldScreen(existing: t);
          },
        );
      },
    );
  }

  Widget _gateScaffold(
    BuildContext context, {
    required String title,
    required String body,
    required String buttonLabel,
    required VoidCallback onPressed,
  }) {
    return Scaffold(
      backgroundColor: EverloreTheme.void1,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => context.pop(),
                child: const Padding(
                  padding: EdgeInsets.only(top: 8, bottom: 16),
                  child: Icon(
                    Icons.arrow_back_ios_new,
                    size: 18,
                    color: EverloreTheme.ash,
                  ),
                ),
              ),
              Text(
                title,
                style: const TextStyle(
                  color: EverloreTheme.parchment,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                body,
                style: const TextStyle(
                  color: EverloreTheme.ash,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onPressed,
                  child: Text(buttonLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

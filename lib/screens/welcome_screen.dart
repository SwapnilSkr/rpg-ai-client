import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../app/theme/nexus_theme.dart';
import '../core/guest/guest_session.dart';
import '../core/l10n/l10n.dart';
import '../shared/widgets/realm_backdrop.dart';
import '../shared/widgets/neu.dart';

/// The landing page shown to unauthenticated users — the gate before the
/// threshold. No technical jargon; pure fantasy invitation.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeIn;
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();
    _fadeIn = CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  /// Opens a guest session and goes on to the first-run questions. If the
  /// session cannot be made the player still has the sign-in door.
  Future<void> _begin() async {
    if (_starting) return;
    setState(() => _starting = true);
    try {
      await GuestSession.instance.start();
      if (!mounted) return;
      context.go('/onboarding');
    } catch (_) {
      if (!mounted) return;
      context.push('/auth');
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: EverloreTheme.void0,
      body: RealmBackdrop(
        child: FadeTransition(
          opacity: _fadeIn,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                children: [
                  const Spacer(flex: 2),

                  const ForgeMark(size: 96),
                  const SizedBox(height: 24),
                  // Trailing letter-spacing would push the name off-centre;
                  // pad it back.
                  Padding(
                    padding: const EdgeInsets.only(left: 6.0),
                    child: Text(
                      'EVERLORE',
                      style: GoogleFonts.cinzel(
                        color: EverloreTheme.gold,
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 6.0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.welcomeTagline,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.ebGaramond(
                      color: EverloreTheme.ash,
                      fontSize: 16,
                      height: 1.5,
                      fontStyle: FontStyle.italic,
                    ),
                  ),

                  const Spacer(flex: 2),

                  Column(
                    children: [
                      _FeatureRow(
                        icon: Icons.psychology_alt,
                        color: EverloreTheme.violet,
                        text: l10n.welcomeFeatureMemory,
                      ),
                      const SizedBox(height: 16),
                      _FeatureRow(
                        icon: Icons.history_edu,
                        color: EverloreTheme.gold,
                        text: l10n.welcomeFeatureChoices,
                      ),
                      const SizedBox(height: 16),
                      _FeatureRow(
                        icon: Icons.explore,
                        color: EverloreTheme.cyanBright,
                        text: l10n.welcomeFeatureCommunity,
                      ),
                    ],
                  ),

                  const Spacer(flex: 2),

                  // The door opens without an account: the journey begins as a
                  // guest, and signing in later keeps everything. Players who
                  // already have an account take the quiet link below.
                  NeuButton(
                    label: l10n.welcomeBegin,
                    icon: Icons.auto_awesome,
                    loading: _starting,
                    onTap: _starting ? null : _begin,
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _starting ? null : () => context.push('/auth'),
                    child: Text(
                      l10n.welcomeExistingAccount,
                      style: TextStyle(
                        fontFamily: EverloreTheme.uiFamily,
                        color: EverloreTheme.ash,
                        fontSize: 14,
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _FeatureRow({
    required this.icon,
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Raised neumorphic glyph token.
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              center: const Alignment(-0.3, -0.4),
              colors: [color.withValues(alpha: 0.18), EverloreTheme.void2],
            ),
            border: Border.all(color: color.withValues(alpha: 0.35)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: 8,
                offset: const Offset(2, 3),
              ),
            ],
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontFamily: EverloreTheme.uiFamily,
              color: EverloreTheme.parchment.withValues(alpha: 0.85),
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}

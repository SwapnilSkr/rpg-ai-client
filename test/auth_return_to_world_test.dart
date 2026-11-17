import 'package:everlore/screens/auth_screen.dart';
import 'package:flutter_test/flutter_test.dart';

AuthExit _exit({
  bool wasGuest = false,
  bool story = false,
  bool world = false,
  bool canPop = true,
  bool profile = false,
}) => authExitAfterSignIn(
  wasGuest: wasGuest,
  returnToStory: story,
  returnToWorld: world,
  canPop: canPop,
  onProfileTab: profile,
);

void main() {
  group('from=world', () {
    test('pops back with success, for a new or existing account', () {
      expect(_exit(world: true), AuthExit.popWithSuccess);
    });

    test('a guest upgrading also pops back with success', () {
      expect(_exit(world: true, wasGuest: true), AuthExit.popWithSuccess);
    });

    test('never routes through onboarding when it can pop', () {
      // byOnboarding is the only outcome that can reach /onboarding.
      expect(_exit(world: true), isNot(AuthExit.byOnboarding));
      expect(_exit(world: true, wasGuest: true), isNot(AuthExit.byOnboarding));
    });

    test('falls back to the old routing when it cannot pop', () {
      expect(_exit(world: true, canPop: false), AuthExit.byOnboarding);
    });
  });

  group('from=story is unchanged', () {
    test('a guest pops back plainly', () {
      expect(_exit(story: true, wasGuest: true), AuthExit.popPlain);
    });

    test('a guest who cannot pop falls back', () {
      expect(
        _exit(story: true, wasGuest: true, canPop: false),
        AuthExit.byOnboarding,
      );
    });

    test('a non-guest still goes by onboarding', () {
      expect(_exit(story: true), AuthExit.byOnboarding);
    });
  });

  group('no param is the old routing', () {
    test('a signed-out sign-in goes by onboarding', () {
      expect(_exit(), AuthExit.byOnboarding);
    });

    test('a guest on the profile tab stays', () {
      expect(_exit(wasGuest: true, profile: true), AuthExit.stay);
    });

    test('a guest elsewhere goes by onboarding', () {
      expect(_exit(wasGuest: true), AuthExit.byOnboarding);
    });
  });
}

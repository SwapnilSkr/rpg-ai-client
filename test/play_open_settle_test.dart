import 'package:flutter_test/flutter_test.dart';

import 'package:everlore/features/play/presentation/play_screen.dart';

void main() {
  group('playStoryHeld: a saved story waits for its snapshot', () {
    test('cached turns are not drawn bare while the snapshot is loading', () {
      expect(
        playStoryHeld(isLoading: true, hasEvents: true, gaveUp: false),
        isTrue,
      );
    });

    test('nothing cached and still loading is held', () {
      expect(
        playStoryHeld(isLoading: true, hasEvents: false, gaveUp: true),
        isTrue,
      );
    });

    test('cached turns show once the snapshot is not coming (offline)', () {
      expect(
        playStoryHeld(isLoading: true, hasEvents: true, gaveUp: true),
        isFalse,
      );
    });

    test('loaded is never held', () {
      expect(
        playStoryHeld(isLoading: false, hasEvents: true, gaveUp: false),
        isFalse,
      );
      expect(
        playStoryHeld(isLoading: false, hasEvents: false, gaveUp: false),
        isFalse,
      );
    });
  });

  group('playHeaderTitleText: the title line keeps its height', () {
    test('an unnamed story still has a line to occupy', () {
      expect(playHeaderTitleText(''), isNotEmpty);
      expect(playHeaderTitleText('').trim(), isEmpty);
    });

    test('a named story shows its title', () {
      expect(playHeaderTitleText('Harrow Point'), 'Harrow Point');
    });
  });

  group('playRevealReady: nothing moves after the reveal', () {
    test('waits for the extent to hold still', () {
      expect(
        playRevealReady(
          stableFrames: playRevealStableFrames - 1,
          choicesPending: false,
          framesWaited: 5,
        ),
        isFalse,
      );
    });

    test('waits for the newest turn\'s choices', () {
      expect(
        playRevealReady(
          stableFrames: playRevealStableFrames,
          choicesPending: true,
          framesWaited: 5,
        ),
        isFalse,
      );
    });

    test('reveals once still and settled', () {
      expect(
        playRevealReady(
          stableFrames: playRevealStableFrames,
          choicesPending: false,
          framesWaited: 5,
        ),
        isTrue,
      );
    });

    test('patience cap still shows the story', () {
      expect(
        playRevealReady(
          stableFrames: 0,
          choicesPending: true,
          framesWaited: playRevealMaxFrames,
        ),
        isTrue,
      );
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:everlore/features/play/presentation/play_screen.dart';

void main() {
  const shown = {'lamp room': 'sala de la lámpara', 'old harbor': 'Marta'};

  test('withShownNames appends shown names after the English ones', () {
    final out = withShownNames(['lamp room', 'cellar'], shown, {});
    expect(out, ['lamp room', 'cellar', 'sala de la lámpara']);
  });

  test('withShownNames skips character-colliding shown names', () {
    final out = withShownNames(['old harbor'], shown, {'marta'});
    expect(out, ['old harbor']);
  });

  test('withShownNames keeps English unchanged with an empty map', () {
    expect(withShownNames(['lamp room'], const {}, {}), ['lamp room']);
  });

  test('entityTagFor maps back and passes unknown names through', () {
    expect(entityTagFor('sala de la lámpara', shown), 'lamp room');
    expect(entityTagFor('cellar', shown), 'cellar');
  });
}

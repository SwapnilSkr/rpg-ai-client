import 'package:everlore/features/play/presentation/widgets/choice_chips.dart';
import 'package:everlore/shared/models/event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a tapped travel choice sends its own send, whatever the label', (
    tester,
  ) async {
    final sent = <String>[];
    // Labels that name a place, in three languages. The second one's send names
    // a different place on purpose: the app no longer rewrites it.
    const choices = [
      Choice(
        label: 'Head for the harbour',
        kind: 'act',
        send: '*I go to the quay.*',
      ),
      Choice(label: 'Ir para o porto', kind: 'act', send: '*Sigo até o cais.*'),
      Choice(label: 'Ir al puerto', kind: 'act', send: '*Voy al muelle.*'),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChoiceChips(
            choices: choices,
            enabled: true,
            onChoose: sent.add,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final c in choices) {
      await tester.tap(find.text(c.label));
      await tester.pump();
    }
    expect(sent, [for (final c in choices) c.send]);
  });
}

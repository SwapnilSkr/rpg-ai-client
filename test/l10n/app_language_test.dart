import 'package:everlore/core/l10n/app_language.dart';
import 'package:everlore/core/l10n/l10n.dart';
import 'package:everlore/core/l10n/language_section.dart';
import 'package:everlore/shared/story_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

AppLanguageController _controller({
  bool visible = true,
  String? stored,
  String phone = '',
  List<String>? writes,
  bool usedBefore = false,
  List<bool>? asks,
}) => AppLanguageController(
  visible: visible,
  read: () async => stored,
  write: (code) async => writes?.add(code),
  usedBefore: () async => usedBefore,
  setAskDue: (due) async => asks?.add(due),
  phoneLanguage: () => phone,
);

Widget _strings(Locale locale) => MaterialApp(
  locale: locale,
  supportedLocales: kAppLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: Builder(
    builder: (context) => Column(
      children: [
        Text(context.l10n.settingsMatureTitle),
        Text(context.l10n.settingsMatureSubtitle),
      ],
    ),
  ),
);

class _FakeGateway implements StoryLanguageGateway {
  _FakeGateway(this.choice);
  StoryLanguageChoice? choice;
  final saved = <String>[];

  @override
  Future<StoryLanguageChoice?> load() async => choice;

  @override
  Future<void> save(String code) async => saved.add(code);
}

void main() {
  group('the two moved strings', () {
    testWidgets('en keeps the original English word for word', (tester) async {
      await tester.pumpWidget(_strings(const Locale('en')));
      expect(find.text('Allow mature themes'), findsOneWidget);
      expect(
        find.text('Needed before a world with mature themes will open.'),
        findsOneWidget,
      );
    });

    testWidgets('pt', (tester) async {
      await tester.pumpWidget(_strings(const Locale('pt')));
      expect(find.text('Permitir temas adultos'), findsOneWidget);
      expect(
        find.text('Necessário para abrir um mundo com temas adultos.'),
        findsOneWidget,
      );
    });

    testWidgets('es', (tester) async {
      await tester.pumpWidget(_strings(const Locale('es')));
      expect(find.text('Permitir temas para adultos'), findsOneWidget);
      expect(
        find.text('Necesario para abrir un mundo con temas para adultos.'),
        findsOneWidget,
      );
    });

    testWidgets('a tree with no localizations reads English', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(builder: (c) => Text(c.l10n.settingsMatureTitle)),
        ),
      );
      expect(find.text('Allow mature themes'), findsOneWidget);
    });
  });

  group('AppLanguageController', () {
    test('first launch follows the phone when it is pt or es', () async {
      final pt = _controller(phone: 'pt');
      await pt.load();
      expect(pt.value, 'pt');
      final es = _controller(phone: 'es');
      await es.load();
      expect(es.value, 'es');
    });

    test('first launch is English for any other phone language', () async {
      for (final phone in ['fr', 'en', '']) {
        final c = _controller(phone: phone);
        await c.load();
        expect(c.value, 'en', reason: phone);
      }
    });

    test('a stored choice beats the phone; junk is ignored', () async {
      final c = _controller(stored: 'es', phone: 'pt');
      await c.load();
      expect(c.value, 'es');
      final junk = _controller(stored: 'xx', phone: 'pt');
      await junk.load();
      expect(junk.value, 'pt');
    });

    test('a player who already used the app stays in English and is owed the '
        'note, whatever the phone speaks', () async {
      for (final phone in ['es', 'pt', 'en', 'fr']) {
        final writes = <String>[];
        final asks = <bool>[];
        final c = _controller(
          phone: phone,
          usedBefore: true,
          writes: writes,
          asks: asks,
        );
        await c.load();
        expect(c.locale, const Locale('en'), reason: phone);
        expect(writes, ['en'], reason: phone);
        expect(asks, [true], reason: phone);
      }
    });

    test(
      'a new install in its phone\'s language keeps it and is owed nothing',
      () async {
        final writes = <String>[];
        final asks = <bool>[];
        final c = _controller(phone: 'es', writes: writes, asks: asks);
        await c.load();
        expect(c.value, 'es');
        // Kept, or the next start would take this player for an old one.
        expect(writes, ['es']);
        expect(asks, isEmpty);
      },
    );

    test('a new install that starts in English is owed the note', () async {
      final asks = <bool>[];
      final c = _controller(phone: 'en', asks: asks);
      await c.load();
      expect(c.value, 'en');
      expect(asks, [true]);
    });

    test('a stored choice is never decided again', () async {
      final writes = <String>[];
      final asks = <bool>[];
      final c = _controller(
        stored: 'es',
        phone: 'pt',
        usedBefore: true,
        writes: writes,
        asks: asks,
      );
      await c.load();
      expect(c.value, 'es');
      expect(writes, isEmpty);
      expect(asks, isEmpty);
    });

    test(
      'the switch off keeps nothing for the release that turns it on',
      () async {
        final writes = <String>[];
        final asks = <bool>[];
        final c = _controller(
          visible: false,
          phone: 'es',
          usedBefore: true,
          writes: writes,
          asks: asks,
        );
        await c.load();
        expect(writes, isEmpty);
        expect(asks, isEmpty);
      },
    );

    test('unreadable storage stays in English and keeps nothing', () async {
      final writes = <String>[];
      final c = AppLanguageController(
        visible: true,
        read: () async => null,
        write: (code) async => writes.add(code),
        usedBefore: () async => throw Exception('locked'),
        setAskDue: (_) async {},
        phoneLanguage: () => 'es',
      );
      await c.load();
      expect(c.value, 'en');
      expect(writes, isEmpty);
    });

    test('set applies at once, persists and notifies', () async {
      final writes = <String>[];
      final c = _controller(writes: writes);
      var notified = 0;
      c.addListener(() => notified++);
      await c.set('pt');
      expect(c.locale, const Locale('pt'));
      expect(writes, ['pt']);
      expect(notified, 1);
      await c.set('xx');
      expect(c.value, 'pt');
    });

    test('the switch off means English for everyone', () async {
      final c = _controller(visible: false, stored: 'pt', phone: 'pt');
      await c.load();
      expect(c.value, 'pt');
      expect(c.locale, const Locale('en'));
    });

    test('the shipped app has the switch on', () {
      expect(kAppLanguageVisible, isTrue);
    });

    test('devicePrimaryLanguage reads the first locale', () {
      expect(devicePrimaryLanguage([const Locale('pt', 'BR')]), 'pt');
      expect(devicePrimaryLanguage(const []), '');
    });
  });

  group('LanguageSection', () {
    Widget host(AppLanguageController c, StoryLanguageGateway g) => MaterialApp(
      supportedLocales: kAppLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: SingleChildScrollView(
          child: LanguageSection(controller: c, gateway: g),
        ),
      ),
    );

    testWidgets('App language changes at once', (tester) async {
      final c = _controller();
      final g = _FakeGateway(null);
      await tester.pumpWidget(host(c, g));
      await tester.pumpAndSettle();
      expect(find.text('App language'), findsOneWidget);
      expect(find.text('Story language'), findsNothing);
      await tester.tap(find.text('App language'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Português'));
      await tester.pumpAndSettle();
      expect(c.value, 'pt');
    });

    testWidgets('Story language lists the server list and saves', (
      tester,
    ) async {
      final c = _controller();
      final g = _FakeGateway(
        const StoryLanguageChoice(
          code: 'en',
          options: [
            StoryLanguage(code: 'en', label: 'English'),
            StoryLanguage(code: 'pt', label: 'Português'),
          ],
        ),
      );
      await tester.pumpWidget(host(c, g));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Story language'));
      await tester.pumpAndSettle();
      expect(find.text('Español'), findsNothing);
      await tester.tap(find.text('Português').last);
      await tester.pumpAndSettle();
      expect(g.saved, ['pt']);
    });
  });
}

import 'package:everlore/core/guide/guide_beat.dart';
import 'package:everlore/core/guide/guide_controller.dart';
import 'package:everlore/core/l10n/app_language.dart';
import 'package:everlore/core/l10n/app_language_offer.dart';
import 'package:everlore/core/l10n/app_language_offer_host.dart';
import 'package:everlore/core/onboarding/interests_store.dart';
import 'package:everlore/core/telemetry/telemetry_vocabulary.dart';
import 'package:everlore/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _Rig {
  _Rig({
    this.due = true,
    this.phone = 'en',
    this.me = const {'suggested_app_language': 'es'},
    bool visible = true,
    String stored = 'en',
    bool Function()? othersIdle,
  }) {
    language = AppLanguageController(
      visible: visible,
      read: () async => stored,
      write: (code) async => written.add(code),
      usedBefore: () async => true,
      setAskDue: (_) async {},
      phoneLanguage: () => phone,
    );
    offer = AppLanguageOffer(
      language: language,
      isDue: () async => due,
      setDue: (value) async => due = value,
      fetch: (path) async {
        fetched.add(path);
        if (me == null) throw Exception('offline');
        return me;
      },
      phoneLanguage: () => phone,
      othersIdle: othersIdle ?? () => this.othersIdle,
      settle: Duration.zero,
      track: (name, props) {
        expect(validateEvent(name, props), isNull, reason: name);
        tracked.add(name);
      },
    )..canInterrupt = () => canInterrupt;
  }
  bool due;
  final String phone;
  Object? me;
  bool othersIdle = true;
  bool canInterrupt = true;
  final written = <String>[];
  final fetched = <String>[];
  final tracked = <String>[];
  late final AppLanguageController language;
  late final AppLanguageOffer offer;

  Future<void> start() async {
    await language.load();
    await offer.onStart();
    await _settle();
  }
}

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 5));

void main() {
  group('AppLanguageOffer', () {
    test('an English phone in Spain is told, never switched', () async {
      final r = _Rig();
      await r.start();
      expect(r.offer.state, isTrue);
      expect(r.fetched, ['/auth/me']);
      expect(r.language.value, 'en', reason: 'told, never switched');
    });

    test('a Portuguese phone is told without asking the server', () async {
      final r = _Rig(phone: 'pt');
      await r.start();
      expect(r.offer.state, isTrue);
      expect(r.fetched, isEmpty);
    });

    test('a pick switches the app and it never comes back', () async {
      final r = _Rig();
      await r.start();
      await r.offer.answer('es');
      expect(r.language.value, 'es');
      expect(r.written, ['es']);
      expect(r.due, isFalse);
      expect(r.tracked, [
        'app_language_offer_shown',
        'app_language_offer_answered',
      ]);
    });

    test('closing keeps English and it never comes back', () async {
      final r = _Rig();
      await r.start();
      await r.offer.answer(null);
      expect(r.language.value, 'en');
      expect(r.written, isEmpty);
      expect(r.due, isFalse);
      r.offer.interruptionEnded();
      await _settle();
      expect(r.offer.state, isFalse);
    });

    test('nobody else is told', () async {
      final notOwed = _Rig(due: false, phone: 'es');
      await notOwed.start();
      expect(notOwed.offer.state, isFalse);

      final off = _Rig(visible: false, phone: 'es');
      await off.start();
      expect(off.offer.state, isFalse);

      // They found the setting first.
      final chosen = _Rig(stored: 'pt');
      await chosen.start();
      expect(chosen.offer.state, isFalse);
      expect(chosen.due, isFalse);

      final london = _Rig(me: const {'suggested_app_language': null});
      await london.start();
      expect(london.offer.state, isFalse);
      expect(london.due, isFalse, reason: 'answered for good, not every start');
    });

    test('offline or an older server: still owed on a later start', () async {
      for (final me in [null, const <String, Object?>{}]) {
        final r = _Rig()..me = me;
        await r.start();
        expect(r.offer.state, isFalse);
        expect(r.due, isTrue);
        r.offer.interruptionEnded();
        await _settle();
        expect(r.fetched, hasLength(1), reason: 'once a start, not per screen');
      }
    });

    test('waits for a story, and for the other sheets', () async {
      final r = _Rig()..canInterrupt = false;
      await r.start();
      expect(r.offer.state, isFalse);
      r
        ..canInterrupt = true
        ..othersIdle = false;
      r.offer.interruptionEnded();
      await _settle();
      expect(r.offer.state, isFalse);
      r.othersIdle = true;
      r.offer.interruptionEnded();
      await _settle();
      expect(r.offer.state, isTrue);
    });
  });

  group('beside a walkthrough', () {
    const flow = GuideFlow(
      id: 'test.note',
      label: 'Note arc',
      beats: [GuideBeat(title: 'Welcome', body: 'Here.')],
    );

    setUp(() async {
      FlutterSecureStorage.setMockInitialValues({});
      GuideController.arcGap = Duration.zero;
      await guide.onSignedOut();
    });
    tearDown(() async {
      guide.isSheetUp = () => false;
      await guide.onSignedOut();
    });

    test('the note waits until the walkthrough is over', () async {
      final r = _Rig(othersIdle: () => !guide.isBusy);
      guide.addListener(r.offer.interruptionEnded);
      addTearDown(() => guide.removeListener(r.offer.interruptionEnded));
      expect(await guide.maybeStart(flow, delay: Duration.zero), isTrue);
      await r.start();
      expect(r.offer.state, isFalse);
      guide.next();
      await _settle();
      expect(r.offer.state, isTrue);
    });

    test('a walkthrough waits until the note is closed', () async {
      final r = _Rig();
      await r.start();
      guide.isSheetUp = () => r.offer.state;
      expect(await guide.maybeStart(flow, delay: Duration.zero), isFalse);
      await r.offer.answer(null);
      guide.sheetClosed();
      await Future<void>.delayed(const Duration(milliseconds: 450));
      expect(guide.activeFlow?.id, flow.id);
    });
  });

  group('InterestsStore', () {
    test(
      'a device counts as used once anything of a player is on it',
      () async {
        FlutterSecureStorage.setMockInitialValues({});
        expect(await InterestsStore.hasUsedAppBefore(), isFalse);
        for (final key in [
          'auth_token',
          'whats_new_memory',
          'onboarding_done',
        ]) {
          FlutterSecureStorage.setMockInitialValues({key: 'x'});
          expect(await InterestsStore.hasUsedAppBefore(), isTrue, reason: key);
        }
        FlutterSecureStorage.setMockInitialValues({'something_else': 'x'});
        expect(await InterestsStore.hasUsedAppBefore(), isFalse);
      },
    );

    test('the note is owed until answered', () async {
      FlutterSecureStorage.setMockInitialValues({});
      expect(await InterestsStore.isAppLanguageAskDue(), isFalse);
      await InterestsStore.setAppLanguageAskDue(true);
      expect(await InterestsStore.isAppLanguageAskDue(), isTrue);
      await InterestsStore.setAppLanguageAskDue(false);
      expect(await InterestsStore.isAppLanguageAskDue(), isFalse);
    });
  });

  group('the sheet', () {
    final navigatorKey = GlobalKey<NavigatorState>();
    Future<void> open(WidgetTester tester, _Rig r) async {
      await tester.pumpWidget(
        ListenableBuilder(
          listenable: r.language,
          builder: (context, _) => MaterialApp(
            navigatorKey: navigatorKey,
            locale: r.language.locale,
            supportedLocales: kAppLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            builder: (context, child) => AppLanguageOfferHost(
              offer: r.offer,
              navigatorKey: navigatorKey,
              child: child!,
            ),
            home: const Scaffold(body: Text('Home')),
          ),
        ),
      );
      await tester.runAsync(r.start);
      await tester.pumpAndSettle();
    }

    testWidgets('reads the same whatever we guessed', (tester) async {
      Future<List<String?>> words(_Rig r) async {
        await open(tester, r);
        final all = tester
            .widgetList<Text>(
              find.descendant(
                of: find.byType(AppLanguageOfferSheet),
                matching: find.byType(Text),
              ),
            )
            .map((t) => t.data)
            .toList();
        await tester.tap(find.text('Got it'));
        await tester.pumpAndSettle();
        await tester.pumpWidget(const SizedBox());
        return all;
      }

      final spain = await words(_Rig());
      final brazil = await words(
        _Rig(me: const {'suggested_app_language': 'pt'}),
      );
      final portuguesePhone = await words(_Rig(phone: 'pt'));
      expect(spain, brazil);
      expect(spain, portuguesePhone);
      expect(spain, containsAllInOrder(['English', 'Português', 'Español']));
      expect(spain.first, 'Everlore speaks more languages');
    });

    testWidgets('marks only the language in use', (tester) async {
      await open(tester, _Rig());
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(find.byIcon(Icons.circle_outlined), findsNWidgets(2));
    });

    testWidgets('a row switches the app at once', (tester) async {
      final r = _Rig();
      await open(tester, r);
      await tester.tap(find.text('Español'));
      await tester.pumpAndSettle();
      expect(r.language.locale, const Locale('es'));
      expect(find.byType(AppLanguageOfferSheet), findsNothing);
      expect(r.due, isFalse);
    });

    testWidgets('Got it, English and a tap outside keep English', (
      tester,
    ) async {
      for (final close in <Future<void> Function()>[
        () => tester.tap(find.text('Got it')),
        () => tester.tap(find.text('English')),
        () => tester.tapAt(const Offset(10, 10)),
      ]) {
        final r = _Rig();
        await open(tester, r);
        expect(find.byType(AppLanguageOfferSheet), findsOneWidget);
        await close();
        await tester.pumpAndSettle();
        expect(r.language.locale, const Locale('en'));
        expect(r.due, isFalse);
        await tester.pumpWidget(const SizedBox());
      }
    });
  });
}

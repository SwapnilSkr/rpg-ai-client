import 'package:everlore/core/auth/auth_service.dart';
import 'package:everlore/features/billing/data/billing_repository.dart';
import 'package:everlore/shared/widgets/everlore_top_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

BillingWallet _wallet(int balance) => BillingWallet(
  tier: 'free',
  balance: balance,
  monthlyInk: 0,
  dailyStorySafetyCap: 0,
  purchasesEnabled: false,
  simulationEnabled: false,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  testWidgets('the header drops the balance on sign-out and never shows it to '
      'the next account', (tester) async {
    final repo = BillingRepository.instance;
    repo.debugSetWallet(_wallet(180));
    addTearDown(repo.clearWallet);

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: EverloreInkBalanceChip())),
    );
    await tester.pump();
    expect(find.text('180'), findsOneWidget);

    await AuthService.logout();
    await tester.pump();
    await tester.pump();

    expect(find.text('180'), findsNothing);
    expect(repo.cachedWallet, isNull);

    // A header mounted after the sign-out starts from nothing too.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: EverloreInkBalanceChip())),
    );
    await tester.pump();
    expect(find.text('180'), findsNothing);

    // The next account's balance is what shows after it arrives.
    repo.debugSetWallet(_wallet(40));
    await tester.pump();
    expect(find.text('40'), findsOneWidget);
  });
}

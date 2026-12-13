import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:messmanager/core/motion/glass_nav_bar.dart';
import 'package:messmanager/features/wallet/presentation/widgets/bazar_invoice_sheet.dart';
import 'package:messmanager/features/wallet/presentation/widgets/deposit_topup_sheet.dart';
import 'package:messmanager/main.dart' as app;

Future<void> _pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 25),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 250));
    if (finder.evaluate().isNotEmpty) return;
  }
  expect(finder, findsWidgets);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('launches on iOS Simulator, signs in, opens quick sheets, toggles meal, and navigates all tabs', (tester) async {
    final originalOnError = FlutterError.onError;
    try {
      await app.main();
      await _pumpUntilFound(tester, find.byType(GlassNavBar), timeout: const Duration(seconds: 25));

      if (find.text('EN').evaluate().isNotEmpty) {
        await tester.tap(find.text('EN'));
      }
      final homeTitle = find.text('Mess Home');
      await _pumpUntilFound(tester, homeTitle, timeout: const Duration(seconds: 25));

      final balanceTitle = find.text('Estimated Available Meal Balance');
      await tester.pump(const Duration(milliseconds: 600));

      if (balanceTitle.evaluate().isEmpty) {
        await tester.tap(find.text('More'));
        final signInCard = find.text('Sign in');
        await _pumpUntilFound(tester, signInCard);
        await tester.tap(signInCard);

        await _pumpUntilFound(tester, find.text('Sign in to Executive Mess'));
        await tester.tap(find.text('Manager'));
        await tester.pump(const Duration(milliseconds: 250));
        await tester.tap(find.text('Sign in'));
      }

      await _pumpUntilFound(tester, balanceTitle, timeout: const Duration(seconds: 25));
      await _pumpUntilFound(tester, find.text('Deposit'));
      expect(find.text('Create Invoice'), findsOneWidget);
      expect(find.text('Pay Due'), findsWidgets);

      await tester.tap(find.text('Deposit'));
      await _pumpUntilFound(tester, find.byType(DepositTopupSheet));
      Navigator.of(tester.element(find.byType(DepositTopupSheet))).pop();
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('Create Invoice'));
      await _pumpUntilFound(tester, find.byType(BazarInvoiceSheet));
      Navigator.of(tester.element(find.byType(BazarInvoiceSheet))).pop();
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('Tomorrow'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(find.widgetWithText(FilterChip, 'Lunch'));
      await _pumpUntilFound(tester, find.text('Meal schedule updated.'));

      await tester.tap(find.text('Meals'));
      await _pumpUntilFound(tester, find.text('Meal Schedule'));

      await tester.tap(find.text('Wallet'));
      await _pumpUntilFound(tester, find.text('Wallet & Bazar'));

      await tester.tap(find.text('Bills'));
      await _pumpUntilFound(tester, find.textContaining('Bills'));

      await tester.tap(find.text('More'));
      await _pumpUntilFound(tester, find.text('Manager Workspace'));

      await tester.tap(find.text('Home'));
      await _pumpUntilFound(tester, homeTitle);

      await tester.tap(find.text('বাং'));
      await _pumpUntilFound(tester, find.text('EN'));

      await tester.tap(find.text('EN'));
      await _pumpUntilFound(tester, homeTitle);

      expect(tester.takeException(), isNull);
    } finally {
      FlutterError.onError = originalOnError;
    }
  });
}

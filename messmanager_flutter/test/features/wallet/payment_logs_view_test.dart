import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:messmanager/core/constants/app_assets.dart';
import 'package:messmanager/core/constants/app_constants.dart';
import 'package:messmanager/core/domain/mess_enums.dart';
import 'package:messmanager/features/wallet/domain/entities/wallet_submission.dart';
import 'package:messmanager/features/wallet/presentation/widgets/payment_log_detail_sheet.dart';
import 'package:messmanager/features/wallet/presentation/widgets/payment_logs_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('displays all mess payment logs, filters by scope/category, and opens detail sheet', (tester) async {
    final logs = <WalletSubmission>[
      WalletSubmission(
        id: 'log_1',
        messId: 'm1',
        cycleId: '2026-12',
        uid: 'u_manager',
        memberName: 'Tariqul Islam',
        type: SubmissionType.depositTopup,
        fundType: FundType.meal,
        status: SubmissionStatus.approved,
        originalAmountPoisha: 400000,
        approvedAmountPoisha: 400000,
        paymentMethod: 'bKash',
        transferReference: 'BK992841',
        submittedAtUtc: DateTime.utc(2026, 12, 11, 10),
      ),
      WalletSubmission(
        id: 'log_2',
        messId: 'm1',
        cycleId: '2026-12',
        uid: 'u_karim',
        memberName: 'Karim Hasan',
        type: SubmissionType.housingPayment,
        fundType: FundType.housing,
        status: SubmissionStatus.approved,
        originalAmountPoisha: 650000,
        approvedAmountPoisha: 650000,
        paymentMethod: 'Bank Transfer',
        transferReference: 'DBBL-44102',
        submittedAtUtc: DateTime.utc(2026, 12, 12, 8),
      ),
      WalletSubmission(
        id: 'log_3',
        messId: 'm1',
        cycleId: '2026-12',
        uid: 'u_rahim',
        memberName: 'Rahim Uddin',
        type: SubmissionType.bazarExpense,
        fundType: FundType.meal,
        status: SubmissionStatus.pending,
        title: 'Chicken & Spices',
        originalAmountPoisha: 185000,
        submittedAtUtc: DateTime.utc(2026, 12, 13, 6),
      ),
    ];

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: AppConstants.supportedLocales,
        path: AppAssets.translationsPath,
        fallbackLocale: AppConstants.enLocale,
        startLocale: AppConstants.enLocale,
        child: Builder(
          builder: (context) => ScreenUtilPlusInit(
            designSize: const Size(375, 812),
            builder: (_, _) => MaterialApp(
              localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...context.localizationDelegates],
              supportedLocales: context.supportedLocales,
              locale: context.locale,
              home: Scaffold(
                body: PaymentLogsView(items: logs, currentUid: 'u_manager', onRefresh: () async {}),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Tariqul Islam'), findsOneWidget);
    expect(find.textContaining('Karim Hasan'), findsOneWidget);
    expect(find.text('Chicken & Spices'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'My Logs'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Tariqul Islam'), findsOneWidget);
    expect(find.textContaining('Karim Hasan'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All Mess'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Housing'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Karim Hasan'), findsOneWidget);
    expect(find.textContaining('Tariqul Islam'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();
    final pendingChip = find.widgetWithText(ChoiceChip, 'Pending');
    await tester.ensureVisible(pendingChip);
    await tester.tap(pendingChip);
    await tester.pumpAndSettle();
    expect(find.text('Chicken & Spices'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Tariqul Islam'));
    await tester.pumpAndSettle();

    expect(find.byType(PaymentLogDetailSheet), findsOneWidget);
    expect(find.text('BK992841'), findsOneWidget);
  });
}

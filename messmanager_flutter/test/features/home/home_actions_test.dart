import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:messmanager/core/constants/app_assets.dart';
import 'package:messmanager/core/constants/app_constants.dart';
import 'package:messmanager/core/domain/mess_enums.dart';
import 'package:messmanager/core/formatting/dhaka_date_formatter.dart';
import 'package:messmanager/core/providers/core_providers.dart';
import 'package:messmanager/core/utils/result.dart';
import 'package:messmanager/features/auth/domain/entities/mess_membership.dart';
import 'package:messmanager/features/bills/data/repositories/bills_repository_impl.dart';
import 'package:messmanager/features/bills/domain/entities/member_bill.dart';
import 'package:messmanager/features/bills/domain/repositories/bills_repository.dart';
import 'package:messmanager/features/bills/presentation/widgets/housing_payment_sheet.dart';
import 'package:messmanager/features/home/domain/entities/member_home_snapshot.dart';
import 'package:messmanager/features/home/presentation/widgets/home_quick_actions.dart';
import 'package:messmanager/features/home/presentation/widgets/money_status_card.dart';
import 'package:messmanager/features/home/presentation/widgets/quick_meal_card.dart';
import 'package:messmanager/features/meals/data/repositories/meals_repository_impl.dart';
import 'package:messmanager/features/meals/domain/entities/meal_order.dart';
import 'package:messmanager/features/meals/domain/repositories/meals_repository.dart';
import 'package:messmanager/features/wallet/data/repositories/wallet_repository_impl.dart';
import 'package:messmanager/features/wallet/domain/entities/bazar_advance.dart';
import 'package:messmanager/features/wallet/domain/entities/shared_bazar_item.dart';
import 'package:messmanager/features/wallet/domain/entities/wallet_submission.dart';
import 'package:messmanager/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:messmanager/features/wallet/presentation/widgets/bazar_invoice_sheet.dart';
import 'package:messmanager/features/wallet/presentation/widgets/deposit_topup_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubMealsRepo implements MealsRepository {
  String? lastDateIso;

  @override
  Future<Result<List<MealOrder>>> fetchMyMeals({required String messId, required String cycleId}) async =>
      const Result.empty();

  @override
  Future<Result<void>> scheduleMeal({
    required String messId,
    required String cycleId,
    required String dateIso,
    required MealSlot slot,
    required bool enabled,
    int guestCount = 0,
  }) async {
    lastDateIso = dateIso;
    return const Result.success(null);
  }
}

class _StubWalletRepo implements WalletRepository {
  @override
  Future<Result<List<BazarAdvance>>> fetchMyAdvances({required String messId}) async => const Result.empty();
  @override
  Future<Result<List<WalletSubmission>>> fetchMySubmissions({required String messId, required String cycleId}) async => const Result.empty();
  @override
  Future<Result<List<SharedBazarItem>>> fetchSharedBazar({required String messId}) async => const Result.empty();
  @override
  Future<Result<void>> requestRefundOrCarryForward({required String messId, required String cycleId, required RefundChoice choice, int requestedAmountPoisha = 0}) async => const Result.success(null);
  @override
  Future<Result<void>> submitBazarInvoice({required String messId, required String cycleId, required String title, required int originalAmountPoisha, required FundingSourceType fundingSource, String? advanceId, int advanceAllocatedPoisha = 0, int personalCreditPoisha = 0, required String purchaseDateIso, List<String> coBuyers = const <String>[]}) async => const Result.success(null);
  @override
  Future<Result<void>> submitDepositTopup({required String messId, required String cycleId, required int amountPoisha, required String paymentMethod, required String transferReference}) async => const Result.success(null);
}

class _StubBillsRepo implements BillsRepository {
  @override
  Future<Result<List<MemberBill>>> fetchMyBills({required String messId, required String cycleId}) async => const Result.empty();
  @override
  Future<Result<void>> submitHousingPayment({required String messId, required String cycleId, required String billId, required int amountPoisha, required String paymentMethod, required String transferReference}) async => const Result.success(null);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('renders MoneyStatusCard, opens quick sheets, and switches Today/Tomorrow meals', (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final mealsRepo = _StubMealsRepo();
    const snapshot = MemberHomeSnapshot(
      messId: 'm1',
      cycleId: '2026-12',
      postedMealBalancePoisha: 485000,
      estimatedMealLiabilityPoisha: 65000,
      estimatedAvailableMealPoisha: 420000,
      suggestedTopUpPoisha: 0,
      housingDuePoisha: 650000,
    );
    const membership = MessMembership(uid: 'u1', messId: 'm1', displayName: 'Tariqul Islam', isManager: true);

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: AppConstants.supportedLocales,
        path: AppAssets.translationsPath,
        fallbackLocale: AppConstants.enLocale,
        startLocale: AppConstants.enLocale,
        child: ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            mealsRepositoryProvider.overrideWithValue(mealsRepo),
            walletRepositoryProvider.overrideWithValue(_StubWalletRepo()),
            billsRepositoryProvider.overrideWithValue(_StubBillsRepo()),
          ],
          child: Builder(
            builder: (context) => ScreenUtilPlusInit(
              designSize: const Size(375, 812),
              builder: (_, _) => MaterialApp(
                localizationsDelegates: [...GlobalMaterialLocalizations.delegates, ...context.localizationDelegates],
                supportedLocales: context.supportedLocales,
                locale: context.locale,
                home: const Scaffold(
                  body: SingleChildScrollView(
                    child: Column(
                      children: [
                        MoneyStatusCard(snapshot: snapshot, membership: membership),
                        HomeQuickActions(housingDuePoisha: 650000, isManager: true),
                        QuickMealCard(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Due Pending'), findsOneWidget);
    expect(find.text('Tariqul Islam'), findsOneWidget);

    await tester.tap(find.text('Deposit'));
    await tester.pumpAndSettle();
    expect(find.byType(DepositTopupSheet), findsOneWidget);
    Navigator.of(tester.element(find.byType(DepositTopupSheet))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create Invoice'));
    await tester.pumpAndSettle();
    expect(find.byType(BazarInvoiceSheet), findsOneWidget);
    Navigator.of(tester.element(find.byType(BazarInvoiceSheet))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Pay Due'));
    await tester.pumpAndSettle();
    expect(find.byType(HousingPaymentSheet), findsOneWidget);
    Navigator.of(tester.element(find.byType(HousingPaymentSheet))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tomorrow'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Lunch'));
    await tester.pumpAndSettle();

    final tomorrow = DhakaDateFormatter.toDhaka(DateTime.now()).add(const Duration(days: 1));
    final tomorrowIso = '${tomorrow.year}-${tomorrow.month.toString().padLeft(2, '0')}-${tomorrow.day.toString().padLeft(2, '0')}';
    expect(mealsRepo.lastDateIso, tomorrowIso);
  });
}

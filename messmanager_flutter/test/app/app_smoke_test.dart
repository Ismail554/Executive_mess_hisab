import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:messmanager/app/app.dart';
import 'package:messmanager/core/constants/app_constants.dart';
import 'package:messmanager/core/domain/mess_enums.dart';
import 'package:messmanager/core/motion/glass_nav_bar.dart';
import 'package:messmanager/core/providers/core_providers.dart';
import 'package:messmanager/core/services/connectivity_service.dart';
import 'package:messmanager/core/utils/result.dart';
import 'package:messmanager/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:messmanager/features/auth/domain/entities/mess_membership.dart';
import 'package:messmanager/features/auth/domain/repositories/auth_repository.dart';
import 'package:messmanager/features/bills/data/repositories/bills_repository_impl.dart';
import 'package:messmanager/features/bills/domain/entities/member_bill.dart';
import 'package:messmanager/features/bills/domain/repositories/bills_repository.dart';
import 'package:messmanager/features/home/data/repositories/home_repository_impl.dart';
import 'package:messmanager/features/home/domain/entities/member_home_snapshot.dart';
import 'package:messmanager/features/home/domain/repositories/home_repository.dart';
import 'package:messmanager/features/meals/data/repositories/meals_repository_impl.dart';
import 'package:messmanager/features/meals/domain/entities/meal_order.dart';
import 'package:messmanager/features/meals/domain/repositories/meals_repository.dart';
import 'package:messmanager/features/wallet/data/repositories/wallet_repository_impl.dart';
import 'package:messmanager/features/wallet/domain/entities/bazar_advance.dart';
import 'package:messmanager/features/wallet/domain/entities/shared_bazar_item.dart';
import 'package:messmanager/features/wallet/domain/entities/wallet_submission.dart';
import 'package:messmanager/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeConnectivity implements IConnectivityService {
  @override
  Future<bool> get isConnected async => true;

  @override
  Stream<bool> get onConnectivityChanged => Stream<bool>.value(true);
}

class _FakeAuthRepo implements AuthRepository {
  @override
  Future<Result<MessMembership>> getCurrentMembership({required String messId}) async => const Result.empty();

  @override
  Future<Result<MessMembership>> signIn({required String email, required String password, required String messId}) async =>
      const Result.empty();

  @override
  Future<Result<void>> signOut() async => const Result.success(null);
}

class _FakeHomeRepo implements HomeRepository {
  @override
  Future<Result<MemberHomeSnapshot>> fetchHomeSnapshot({required String messId}) async {
    return Result.success(
      MemberHomeSnapshot(
        messId: messId,
        cycleId: '2026-12',
        postedMealBalancePoisha: 250000,
        estimatedAvailableMealPoisha: 185000,
        housingDuePoisha: 650000,
        provisionalMealRatePoisha: 6500,
      ),
    );
  }
}

class _FakeMealsRepo implements MealsRepository {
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
  }) async =>
      const Result.success(null);
}

class _FakeWalletRepo implements WalletRepository {
  @override
  Future<Result<List<BazarAdvance>>> fetchMyAdvances({required String messId}) async => const Result.empty();

  @override
  Future<Result<List<WalletSubmission>>> fetchMySubmissions({required String messId, required String cycleId}) async =>
      const Result.empty();

  @override
  Future<Result<List<SharedBazarItem>>> fetchSharedBazar({required String messId}) async => const Result.empty();

  @override
  Future<Result<void>> requestRefundOrCarryForward({
    required String messId,
    required String cycleId,
    required RefundChoice choice,
    int requestedAmountPoisha = 0,
  }) async =>
      const Result.success(null);

  @override
  Future<Result<void>> submitBazarInvoice({
    required String messId,
    required String cycleId,
    required String title,
    required int originalAmountPoisha,
    required FundingSourceType fundingSource,
    String? advanceId,
    int advanceAllocatedPoisha = 0,
    int personalCreditPoisha = 0,
    required String purchaseDateIso,
    List<String> coBuyers = const <String>[],
  }) async =>
      const Result.success(null);

  @override
  Future<Result<void>> submitDepositTopup({
    required String messId,
    required String cycleId,
    required int amountPoisha,
    required String paymentMethod,
    required String transferReference,
  }) async =>
      const Result.success(null);
}

class _FakeBillsRepo implements BillsRepository {
  @override
  Future<Result<List<MemberBill>>> fetchMyBills({required String messId, required String cycleId}) async =>
      const Result.empty();

  @override
  Future<Result<void>> submitHousingPayment({
    required String messId,
    required String cycleId,
    required String billId,
    required int amountPoisha,
    required String paymentMethod,
    required String transferReference,
  }) async =>
      const Result.success(null);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('boots Splash -> Home and navigates across V4 tabs', (tester) async {
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: AppConstants.supportedLocales,
        path: 'assets/translations',
        fallbackLocale: AppConstants.enLocale,
        startLocale: AppConstants.enLocale,
        child: ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            connectivityServiceProvider.overrideWithValue(_FakeConnectivity()),
            authRepositoryProvider.overrideWithValue(_FakeAuthRepo()),
            homeRepositoryProvider.overrideWithValue(_FakeHomeRepo()),
            mealsRepositoryProvider.overrideWithValue(_FakeMealsRepo()),
            walletRepositoryProvider.overrideWithValue(_FakeWalletRepo()),
            billsRepositoryProvider.overrideWithValue(_FakeBillsRepo()),
          ],
          child: const ExecutiveMessHisabApp(splashDuration: Duration(milliseconds: 10)),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();

    expect(find.byType(GlassNavBar), findsOneWidget);
    expect(find.textContaining('1,850'), findsOneWidget);

    await tester.tap(find.text('Meals'));
    await tester.pumpAndSettle();
    expect(find.text('Meal Schedule'), findsOneWidget);

    await tester.tap(find.text('Wallet'));
    await tester.pumpAndSettle();
    expect(find.text('Wallet & Bazar'), findsOneWidget);

    await tester.tap(find.text('Bills'));
    await tester.pumpAndSettle();
    expect(find.text('Bills & Housing'), findsOneWidget);
  });
}

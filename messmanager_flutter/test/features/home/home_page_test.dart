import 'dart:async';
import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:messmanager/core/constants/app_constants.dart';
import 'package:messmanager/core/domain/mess_enums.dart';
import 'package:messmanager/core/errors/failures.dart';
import 'package:messmanager/core/providers/core_providers.dart';
import 'package:messmanager/core/services/connectivity_service.dart';
import 'package:messmanager/core/utils/result.dart';
import 'package:messmanager/core/widgets/app_empty_state.dart';
import 'package:messmanager/core/widgets/app_error_state.dart';
import 'package:messmanager/core/widgets/app_offline_banner.dart';
import 'package:messmanager/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:messmanager/features/auth/domain/entities/mess_membership.dart';
import 'package:messmanager/features/auth/domain/repositories/auth_repository.dart';
import 'package:messmanager/features/home/data/repositories/home_repository_impl.dart';
import 'package:messmanager/features/home/domain/entities/member_home_snapshot.dart';
import 'package:messmanager/features/home/domain/repositories/home_repository.dart';
import 'package:messmanager/features/home/presentation/pages/home_page.dart';
import 'package:messmanager/features/home/presentation/widgets/home_balance_card.dart';
import 'package:messmanager/features/home/presentation/widgets/home_shimmer.dart';
import 'package:messmanager/features/home/presentation/widgets/quick_meal_card.dart';
import 'package:messmanager/features/meals/data/repositories/meals_repository_impl.dart';
import 'package:messmanager/features/meals/domain/entities/meal_order.dart';
import 'package:messmanager/features/meals/domain/repositories/meals_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MapAssetLoader extends AssetLoader {
  const _MapAssetLoader(this.data);
  final Map<String, dynamic> data;
  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) => Future.value(data);
}

class _FakeConnectivity implements IConnectivityService {
  _FakeConnectivity({this.connected = true});
  final bool connected;
  @override
  Future<bool> get isConnected async => connected;
  @override
  Stream<bool> get onConnectivityChanged => Stream<bool>.value(connected);
}

class _FakeAuthRepo implements AuthRepository {
  @override
  Future<Result<MessMembership>> getCurrentMembership({required String messId}) async => const Result.empty();
  @override
  Future<Result<MessMembership>> signIn({required String email, required String password, required String messId}) async => const Result.empty();
  @override
  Future<Result<void>> signOut() async => const Result.success(null);
}

class _FakeHomeRepo implements HomeRepository {
  _FakeHomeRepo(this._handler);
  final Future<Result<MemberHomeSnapshot>> Function() _handler;
  int fetchCalls = 0;
  @override
  Future<Result<MemberHomeSnapshot>> fetchHomeSnapshot({required String messId}) { fetchCalls += 1; return _handler(); }
}

class _FakeMealsRepo implements MealsRepository {
  int scheduleCalls = 0;
  MealSlot? lastSlot;
  bool? lastEnabled;
  @override
  Future<Result<List<MealOrder>>> fetchMyMeals({required String messId, required String cycleId}) async => const Result.empty();
  @override
  Future<Result<void>> scheduleMeal({
    required String messId, required String cycleId, required String dateIso,
    required MealSlot slot, required bool enabled, int guestCount = 0,
  }) async { scheduleCalls += 1; lastSlot = slot; lastEnabled = enabled; return const Result.success(null); }
}

const _sampleSnapshot = MemberHomeSnapshot(
  messId: 'executive_mess_1', cycleId: '2026-12',
  postedMealBalancePoisha: 250000, estimatedAvailableMealPoisha: 185000,
  suggestedTopUpPoisha: 65000, housingDuePoisha: 650000, provisionalMealRatePoisha: 6500,
);

Future<void> _pumpHome(
  WidgetTester tester, {
  required SharedPreferences prefs, required Map<String, dynamic> enJson,
  required HomeRepository homeRepo, MealsRepository? mealsRepo,
  bool connected = true, bool settle = true,
}) async {
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: AppConstants.supportedLocales, path: 'assets/translations',
      fallbackLocale: AppConstants.enLocale, startLocale: AppConstants.enLocale,
      assetLoader: _MapAssetLoader(enJson),
      child: ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          connectivityServiceProvider.overrideWithValue(_FakeConnectivity(connected: connected)),
          authRepositoryProvider.overrideWithValue(_FakeAuthRepo()),
          homeRepositoryProvider.overrideWithValue(homeRepo),
          mealsRepositoryProvider.overrideWithValue(mealsRepo ?? _FakeMealsRepo()),
        ],
        child: Builder(
          builder: (context) => ScreenUtilPlusInit(
            designSize: const Size(375, 812), minTextAdapt: true,
            builder: (context, _) => MaterialApp(
              localizationsDelegates: context.localizationDelegates,
              supportedLocales: context.supportedLocales, locale: context.locale,
              home: const HomePage(),
            ),
          ),
        ),
      ),
    ),
  );
  if (settle) { await tester.pumpAndSettle(); } else { await tester.pump(); await tester.pump(const Duration(milliseconds: 50)); }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences prefs;
  late Map<String, dynamic> enJson;

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await EasyLocalization.ensureInitialized();
    prefs = await SharedPreferences.getInstance();
    enJson = json.decode(await rootBundle.loadString('assets/translations/en.json')) as Map<String, dynamic>;
  });

  testWidgets('renders HomeShimmer during ViewStatus.loading', (tester) async {
    final completer = Completer<Result<MemberHomeSnapshot>>();
    await _pumpHome(tester, prefs: prefs, enJson: enJson, homeRepo: _FakeHomeRepo(() => completer.future), settle: false);
    expect(find.byType(HomeShimmer), findsOneWidget);
    completer.complete(const Result.success(_sampleSnapshot));
  });

  testWidgets('renders AppEmptyState and QuickMealCard on ViewStatus.empty', (tester) async {
    await _pumpHome(tester, prefs: prefs, enJson: enJson, homeRepo: _FakeHomeRepo(() async => const Result.empty()));
    expect(find.byType(AppEmptyState), findsOneWidget);
    expect(find.byType(QuickMealCard), findsOneWidget);
    expect(find.text('No active cycle snapshot'), findsOneWidget);
  });

  testWidgets('renders AppErrorState and triggers retry callback on ViewStatus.error', (tester) async {
    var shouldFail = true;
    final repo = _FakeHomeRepo(() async => shouldFail ? const Result.error(ServerFailure()) : const Result.success(_sampleSnapshot));
    await _pumpHome(tester, prefs: prefs, enJson: enJson, homeRepo: repo);
    expect(find.byType(AppErrorState), findsOneWidget);
    expect(repo.fetchCalls, 1);

    shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(repo.fetchCalls, 2);
    expect(find.byType(HomeBalanceCard), findsNWidgets(2));
  });

  testWidgets('renders AppOfflineBanner when isOffline is true', (tester) async {
    await _pumpHome(tester, prefs: prefs, enJson: enJson, connected: false, homeRepo: _FakeHomeRepo(() async => const Result.success(_sampleSnapshot)));
    expect(find.byType(AppOfflineBanner), findsOneWidget);
    expect(find.text('You are offline. Financial writes wait for server validation.'), findsOneWidget);
  });

  testWidgets('renders isolated Meal vs Housing fund cards and toggles Quick Meal chips', (tester) async {
    final mealsRepo = _FakeMealsRepo();
    await _pumpHome(tester, prefs: prefs, enJson: enJson, mealsRepo: mealsRepo, homeRepo: _FakeHomeRepo(() async => const Result.success(_sampleSnapshot)));
    expect(find.byType(HomeBalanceCard), findsNWidgets(2));
    expect(find.text('Meal Fund'), findsOneWidget);
    expect(find.text('Housing Fund'), findsOneWidget);
    expect(find.textContaining('1,850'), findsOneWidget);
    expect(find.textContaining('6,500'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilterChip, 'Lunch'));
    await tester.pumpAndSettle();
    expect(mealsRepo.scheduleCalls, 1);
    expect(mealsRepo.lastSlot, MealSlot.lunch);
    expect(mealsRepo.lastEnabled, isTrue);
  });
}

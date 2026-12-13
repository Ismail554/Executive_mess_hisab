import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:messmanager/core/constants/app_constants.dart';
import 'package:messmanager/core/providers/core_providers.dart';
import 'package:messmanager/core/utils/result.dart';
import 'package:messmanager/features/settlement/data/repositories/settlement_repository_impl.dart';
import 'package:messmanager/features/settlement/domain/entities/settlement_models.dart';
import 'package:messmanager/features/settlement/domain/repositories/settlement_repository.dart';
import 'package:messmanager/features/settlement/presentation/pages/settlement_matrix_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MapAssetLoader extends AssetLoader {
  const _MapAssetLoader(this.data);
  final Map<String, dynamic> data;
  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) => Future.value(data);
}

class _FakeSettlementRepo implements SettlementRepository {
  _FakeSettlementRepo(this.matrix);
  final CycleSettlementMatrix matrix;

  @override
  Future<Result<CycleSettlementMatrix>> fetchSettlementMatrix({
    required String messId,
    required String cycleId,
    bool recompute = false,
  }) async =>
      Result.success(matrix);

  @override
  Future<Result<void>> createSpecialEvent({
    required String messId,
    required String cycleId,
    required String title,
    required String eventDateIso,
    String notes = '',
  }) async =>
      const Result.success(null);

  @override
  Future<Result<void>> recordSpecialEventEntry({
    required String messId,
    required String eventId,
    required String entryType,
    String memberName = '',
    String itemName = '',
    required int amountPoisha,
  }) async =>
      const Result.success(null);
}

const _sampleMatrix = CycleSettlementMatrix(
  messId: 'executive_mess_1',
  cycleId: '2026-12',
  cycleLabel: 'Nov 10 – Dec 10, 2026',
  startDateIso: '2026-11-10',
  endDateIso: '2026-12-10',
  totalTakaPoisha: 2185000,
  totalBazarPoisha: 2012500,
  cashInHandPoisha: 172500,
  totalMeals: 373,
  mealRatePoisha: 5395,
  foodRows: <FoodMatrixRow>[
    FoodMatrixRow(uid: 'u_manager', memberCode: 'EH-001', displayName: 'MD. Ismail Hossain', totalPayPoisha: 278900, totalMeals: 54, totalCostPoisha: 291354, owedOrDuePoisha: -12454, securityDepositPoisha: 250000, mealAdvancePoisha: 225000),
    FoodMatrixRow(uid: 'u_farhan', memberCode: 'EH-002', displayName: 'Farhan Shahariar', totalPayPoisha: 308000, totalMeals: 41, totalCostPoisha: 221213, owedOrDuePoisha: 86787, securityDepositPoisha: 250000, mealAdvancePoisha: 225000),
  ],
  housingRows: <HousingMatrixRow>[
    HousingMatrixRow(uid: 'u_manager', memberCode: 'EH-001', displayName: 'MD. Ismail Hossain', seatRentPoisha: 345000, gasPoisha: 41500, internetPoisha: 12300, electricityPoisha: 33300, utilityTotalPoisha: 87100, khalaBillPoisha: 60000, housingTotalPoisha: 492100),
  ],
  housingTotals: HousingMatrixTotals(seatRentPoisha: 2985000, utilityTotalPoisha: 751900, khalaBillPoisha: 540000, housingTotalPoisha: 4276900, securityDepositPoisha: 2250000),
  memberExits: <MemberExitSummary>[
    MemberExitSummary(id: 'exit_ruhul', displayName: 'Ruhul Amin', returnableDepositPoisha: 200000, totalDuesPoisha: 81800, netDuePoisha: -118200),
    MemberExitSummary(id: 'exit_salah', displayName: 'Salah Uddin', returnableDepositPoisha: 150000, totalDuesPoisha: 93000, netDuePoisha: -57000),
  ],
  specialEvents: <SpecialEventSummary>[
    SpecialEventSummary(id: 'event_duck_party', title: 'Duck Party', eventDateIso: '2026-11-28', contributions: <SpecialEventContribution>[SpecialEventContribution(memberName: 'Farhan Shahariar', amountPoisha: 50000)], expenses: <SpecialEventExpense>[SpecialEventExpense(itemName: 'Duck', amountPoisha: 120000)], totalCollectedPoisha: 525000, totalExpensePoisha: 175000, remainingBalancePoisha: 350000),
  ],
);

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

  testWidgets('renders Foods, Housing & Events/Exits tabs accurately', (tester) async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: AppConstants.supportedLocales,
        path: 'assets/translations',
        fallbackLocale: AppConstants.enLocale,
        startLocale: AppConstants.enLocale,
        assetLoader: _MapAssetLoader(enJson),
        child: ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            settlementRepositoryProvider.overrideWithValue(_FakeSettlementRepo(_sampleMatrix)),
          ],
          child: Builder(
            builder: (context) => ScreenUtilPlusInit(
              designSize: const Size(375, 812),
              minTextAdapt: true,
              builder: (context, _) => MaterialApp(
                localizationsDelegates: context.localizationDelegates,
                supportedLocales: context.supportedLocales,
                locale: context.locale,
                home: const SettlementMatrixPage(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('21,850'), findsOneWidget);
    expect(find.textContaining('20,125'), findsOneWidget);
    expect(find.text('MD. Ismail Hossain'), findsOneWidget);

    await tester.tap(find.text('Rent & Utils'));
    await tester.pumpAndSettle();
    expect(find.textContaining('42,769'), findsOneWidget);
    expect(find.textContaining('4,921'), findsOneWidget);

    await tester.tap(find.text('Events & Exits'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Duck Party'), findsOneWidget);
    expect(find.text('Ruhul Amin'), findsOneWidget);
    expect(find.text('Salah Uddin'), findsOneWidget);
  });
}

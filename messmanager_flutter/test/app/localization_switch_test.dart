import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:messmanager/app/app.dart';
import 'package:messmanager/core/constants/app_assets.dart';
import 'package:messmanager/core/constants/app_constants.dart';
import 'package:messmanager/core/domain/mess_enums.dart';
import 'package:messmanager/core/providers/core_providers.dart';
import 'package:messmanager/core/services/connectivity_service.dart';
import 'package:messmanager/core/utils/result.dart';
import 'package:messmanager/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:messmanager/features/auth/domain/entities/mess_membership.dart';
import 'package:messmanager/features/auth/domain/repositories/auth_repository.dart';
import 'package:messmanager/features/home/data/repositories/home_repository_impl.dart';
import 'package:messmanager/features/home/domain/entities/member_home_snapshot.dart';
import 'package:messmanager/features/home/domain/repositories/home_repository.dart';
import 'package:messmanager/features/meals/data/repositories/meals_repository_impl.dart';
import 'package:messmanager/features/meals/domain/entities/meal_order.dart';
import 'package:messmanager/features/meals/domain/repositories/meals_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _OnlineConnectivity implements IConnectivityService {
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
  Future<Result<MemberHomeSnapshot>> fetchHomeSnapshot({required String messId}) async => const Result.empty();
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('switches between English and Bangla without MaterialLocalizations errors', (tester) async {
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: AppConstants.supportedLocales,
        path: AppAssets.translationsPath,
        fallbackLocale: AppConstants.enLocale,
        startLocale: AppConstants.enLocale,
        child: ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            connectivityServiceProvider.overrideWithValue(_OnlineConnectivity()),
            authRepositoryProvider.overrideWithValue(_FakeAuthRepo()),
            homeRepositoryProvider.overrideWithValue(_FakeHomeRepo()),
            mealsRepositoryProvider.overrideWithValue(_FakeMealsRepo()),
          ],
          child: const ExecutiveMessHisabApp(splashDuration: Duration(milliseconds: 10)),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(find.text('Mess Home'), findsOneWidget);
    expect(find.text('বাং'), findsOneWidget);

    await tester.tap(find.text('বাং'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('EN'), findsOneWidget);
    expect(find.text('মেস হোম'), findsOneWidget);
  });
}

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
import 'package:messmanager/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:messmanager/features/auth/domain/entities/mess_membership.dart';
import 'package:messmanager/features/auth/domain/repositories/auth_repository.dart';
import 'package:messmanager/features/more/presentation/pages/more_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MapAssetLoader extends AssetLoader {
  const _MapAssetLoader(this.data);
  final Map<String, dynamic> data;
  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) => Future.value(data);
}

class _FakeAuthRepo implements AuthRepository {
  _FakeAuthRepo(this._membership);
  final MessMembership? _membership;

  @override
  Future<Result<MessMembership>> getCurrentMembership({required String messId}) async {
    if (_membership == null) return const Result.empty();
    return Result.success(_membership);
  }

  @override
  Future<Result<MessMembership>> signIn({required String email, required String password, required String messId}) async =>
      const Result.empty();

  @override
  Future<Result<void>> signOut() async => const Result.success(null);
}

Future<void> _pumpMorePage(
  WidgetTester tester, {
  required SharedPreferences prefs,
  required Map<String, dynamic> enJson,
  required MessMembership? membership,
}) async {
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
          authRepositoryProvider.overrideWithValue(_FakeAuthRepo(membership)),
        ],
        child: Builder(
          builder: (context) => ScreenUtilPlusInit(
            designSize: const Size(375, 812),
            minTextAdapt: true,
            builder: (context, _) => MaterialApp(
              localizationsDelegates: context.localizationDelegates,
              supportedLocales: context.supportedLocales,
              locale: context.locale,
              home: const MorePage(),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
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

  testWidgets('hides Manager Workspace tile when membership is null', (tester) async {
    await _pumpMorePage(tester, prefs: prefs, enJson: enJson, membership: null);

    expect(find.text('Manager Workspace'), findsNothing);
    expect(find.text('Sign in'), findsOneWidget);
  });

  testWidgets('hides Manager Workspace tile for standard member without operational roles', (tester) async {
    await _pumpMorePage(
      tester,
      prefs: prefs,
      enJson: enJson,
      membership: const MessMembership(
        uid: 'u_member',
        messId: 'executive_mess_1',
        displayName: 'Resident Member',
        isManager: false,
        isTreasurer: false,
        isAuditor: false,
      ),
    );

    expect(find.text('Manager Workspace'), findsNothing);
    expect(find.text('Sign out'), findsOneWidget);
  });

  testWidgets('shows Manager Workspace tile when membership has isManager true', (tester) async {
    await _pumpMorePage(
      tester,
      prefs: prefs,
      enJson: enJson,
      membership: const MessMembership(
        uid: 'u_manager',
        messId: 'executive_mess_1',
        displayName: 'Mess Manager',
        isManager: true,
      ),
    );

    expect(find.text('Manager Workspace'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
  });
}

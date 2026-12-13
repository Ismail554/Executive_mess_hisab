import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/storage_keys.dart';
import '../firebase/callable_gateway.dart';
import '../services/connectivity_service.dart';
import '../storage/local_storage_service.dart';

part 'core_providers.g.dart';

@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) {
  throw UnimplementedError('Override sharedPreferencesProvider in ProviderScope');
}

@Riverpod(keepAlive: true)
bool firebaseReady(Ref ref) => false;

@Riverpod(keepAlive: true)
ILocalStorageService localStorageService(Ref ref) {
  return LocalStorageService(ref.watch(sharedPreferencesProvider));
}

@Riverpod(keepAlive: true)
IConnectivityService connectivityService(Ref ref) {
  return ConnectivityService();
}

@Riverpod(keepAlive: true)
CallableGateway callableGateway(Ref ref) {
  return FirebaseCallableGateway();
}

@Riverpod(keepAlive: true)
class ThemeModeController extends _$ThemeModeController {
  @override
  ThemeMode build() {
    final saved = ref.watch(localStorageServiceProvider).getString(StorageKeys.themeMode);
    return switch (saved) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final serialized = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
    };
    await ref.read(localStorageServiceProvider).setString(StorageKeys.themeMode, serialized);
  }
}

@Riverpod(keepAlive: true)
class ActiveMessIdController extends _$ActiveMessIdController {
  static const String defaultMessId = 'executive_mess_1';

  @override
  String build() {
    final saved = ref.watch(localStorageServiceProvider).getString(StorageKeys.activeMessId);
    return (saved != null && saved.isNotEmpty) ? saved : defaultMessId;
  }

  Future<void> setMessId(String messId) async {
    if (messId.trim().isEmpty) return;
    state = messId.trim();
    await ref.read(localStorageServiceProvider).setString(StorageKeys.activeMessId, state);
  }
}

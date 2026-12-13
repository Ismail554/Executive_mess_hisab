import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../core/constants/app_constants.dart';
import 'environment.dart';

/// Environment-aware runtime configuration loaded from `.env` with safe defaults.
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.appName,
    required this.defaultCurrency,
    required this.defaultTimeZone,
    required this.useEmulators,
    required this.emulatorHost,
    required this.authEmulatorPort,
    required this.firestoreEmulatorPort,
    required this.functionsEmulatorPort,
    required this.storageEmulatorPort,
    required this.enableLogging,
  });

  final Environment environment;
  final String appName;
  final String defaultCurrency;
  final String defaultTimeZone;
  final bool useEmulators;
  final String emulatorHost;
  final int authEmulatorPort;
  final int firestoreEmulatorPort;
  final int functionsEmulatorPort;
  final int storageEmulatorPort;
  final bool enableLogging;

  static AppConfig? _instance;
  static bool get isInitialized => _instance != null;
  static AppConfig get current => _instance ?? AppConfig.fromEnv();

  static void initialize(AppConfig config) {
    _instance = config;
  }

  factory AppConfig.fromEnv({Environment environment = Environment.dev}) {
    final env = dotenv.isInitialized ? dotenv.env : const <String, String>{};
    return AppConfig(
      environment: environment,
      appName: _nonEmpty(env['APP_NAME']) ?? AppConstants.defaultAppName,
      defaultCurrency: _nonEmpty(env['DEFAULT_CURRENCY']) ?? AppConstants.defaultCurrency,
      defaultTimeZone: _nonEmpty(env['DEFAULT_TIMEZONE']) ?? AppConstants.defaultTimeZone,
      useEmulators: _parseBool(env['USE_FIREBASE_EMULATORS'], fallback: environment == Environment.dev),
      emulatorHost: _nonEmpty(env['EMULATOR_HOST']) ?? 'localhost',
      authEmulatorPort: _parseInt(env['AUTH_EMULATOR_PORT'], fallback: 9099),
      firestoreEmulatorPort: _parseInt(env['FIRESTORE_EMULATOR_PORT'], fallback: 8080),
      functionsEmulatorPort: _parseInt(env['FUNCTIONS_EMULATOR_PORT'], fallback: 5001),
      storageEmulatorPort: _parseInt(env['STORAGE_EMULATOR_PORT'], fallback: 9199),
      enableLogging: _parseBool(env['ENABLE_LOGGING'], fallback: environment != Environment.prod),
    );
  }

  static String? _nonEmpty(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return value.trim();
  }

  static bool _parseBool(String? value, {required bool fallback}) {
    if (value == null || value.trim().isEmpty) return fallback;
    return value.trim().toLowerCase() == 'true';
  }

  static int _parseInt(String? value, {required int fallback}) {
    return int.tryParse(value?.trim() ?? '') ?? fallback;
  }
}

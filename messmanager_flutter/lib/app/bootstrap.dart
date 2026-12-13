import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_assets.dart';
import '../core/constants/app_constants.dart';
import '../core/firebase/emulator_config.dart';
import '../core/providers/core_providers.dart';
import '../core/utils/app_logger.dart';
import '../firebase_options.dart';
import 'app.dart';
import 'config/app_config.dart';
import 'config/environment.dart';

/// Initializes localization, environment config, Firebase, and root error hooks.
Future<void> bootstrap(Environment environment) async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await _loadEnvironment();

  final config = AppConfig.fromEnv(environment: environment);
  AppConfig.initialize(config);

  final firebaseInitialized = await _initializeFirebase(config);
  final prefs = await SharedPreferences.getInstance();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppLogger.error('FlutterError', details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.error('Uncaught platform error', error, stack);
    return true;
  };

  runApp(
    EasyLocalization(
      supportedLocales: AppConstants.supportedLocales,
      path: AppAssets.translationsPath,
      fallbackLocale: AppConstants.enLocale,
      child: ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          firebaseReadyProvider.overrideWithValue(firebaseInitialized),
        ],
        child: const ExecutiveMessHisabApp(),
      ),
    ),
  );
}

Future<void> _loadEnvironment() async {
  try {
    await dotenv.load(fileName: '.env');
  } on Object {
    try {
      await dotenv.load(fileName: '.env.example');
    } on Object {
      AppLogger.info('No .env file bundled; using AppConfig defaults.');
    }
  }
}

Future<bool> _initializeFirebase(AppConfig config) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    }
    if (config.useEmulators) {
      final host = (!kIsWeb && defaultTargetPlatform == TargetPlatform.android && config.emulatorHost == 'localhost')
          ? '10.0.2.2'
          : config.emulatorHost;
      await FirebaseEmulatorConfig.configure(
        host: host,
        authPort: config.authEmulatorPort,
        firestorePort: config.firestoreEmulatorPort,
        functionsPort: config.functionsEmulatorPort,
        storagePort: config.storageEmulatorPort,
      );
    }
    return true;
  } on Object catch (e) {
    AppLogger.info('Firebase awaiting emulator/native setup: $e');
    return false;
  }
}

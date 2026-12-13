import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// Default [FirebaseOptions] pre-wired for the local `demo-executive-mess-hisab` project.
///
/// Replace via `flutterfire configure` when binding to a live Firebase project.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => android,
      TargetPlatform.iOS => ios,
      TargetPlatform.macOS => macos,
      _ => android,
    };
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: String.fromEnvironment(
      'FIREBASE_WEB_API_KEY',
      defaultValue: 'A-demo-emulator-web-placeholder-0000001',
    ),
    appId: '1:100000000000:web:0000000000000000000000',
    messagingSenderId: '100000000000',
    projectId: 'demo-executive-mess-hisab',
    authDomain: 'demo-executive-mess-hisab.firebaseapp.com',
    storageBucket: 'demo-executive-mess-hisab.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: String.fromEnvironment(
      'FIREBASE_ANDROID_API_KEY',
      defaultValue: 'A-demo-emulator-and-placeholder-0000001',
    ),
    appId: '1:100000000000:android:0000000000000000000000',
    messagingSenderId: '100000000000',
    projectId: 'demo-executive-mess-hisab',
    storageBucket: 'demo-executive-mess-hisab.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: String.fromEnvironment(
      'FIREBASE_IOS_API_KEY',
      defaultValue: 'A-demo-emulator-ios-placeholder-0000001',
    ),
    appId: '1:100000000000:ios:0000000000000000000000',
    messagingSenderId: '100000000000',
    projectId: 'demo-executive-mess-hisab',
    storageBucket: 'demo-executive-mess-hisab.firebasestorage.app',
    iosBundleId: 'com.example.messmanager',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: String.fromEnvironment(
      'FIREBASE_MACOS_API_KEY',
      defaultValue: 'A-demo-emulator-mac-placeholder-0000001',
    ),
    appId: '1:100000000000:ios:0000000000000000000000',
    messagingSenderId: '100000000000',
    projectId: 'demo-executive-mess-hisab',
    storageBucket: 'demo-executive-mess-hisab.firebasestorage.app',
    iosBundleId: 'com.example.messmanager',
  );
}

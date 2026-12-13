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
    apiKey: 'AIzaSyDemoExecutiveMessHisabWebKey000000',
    appId: '1:100000000000:web:0000000000000000000000',
    messagingSenderId: '100000000000',
    projectId: 'demo-executive-mess-hisab',
    authDomain: 'demo-executive-mess-hisab.firebaseapp.com',
    storageBucket: 'demo-executive-mess-hisab.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDemoExecutiveMessHisabAndroidKey000',
    appId: '1:100000000000:android:0000000000000000000000',
    messagingSenderId: '100000000000',
    projectId: 'demo-executive-mess-hisab',
    storageBucket: 'demo-executive-mess-hisab.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDemoExecutiveMessHisabIosKey000000',
    appId: '1:100000000000:ios:0000000000000000000000',
    messagingSenderId: '100000000000',
    projectId: 'demo-executive-mess-hisab',
    storageBucket: 'demo-executive-mess-hisab.firebasestorage.app',
    iosBundleId: 'com.messmanager.executiveMessHisab',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDemoExecutiveMessHisabMacKey000000',
    appId: '1:100000000000:ios:0000000000000000000000',
    messagingSenderId: '100000000000',
    projectId: 'demo-executive-mess-hisab',
    storageBucket: 'demo-executive-mess-hisab.firebasestorage.app',
    iosBundleId: 'com.messmanager.executiveMessHisab',
  );
}

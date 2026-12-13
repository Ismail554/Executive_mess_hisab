import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../utils/app_logger.dart';

/// Wires local Firebase Emulator Suite instances when running in emulator mode.
abstract final class FirebaseEmulatorConfig {
  static Future<void> configure({
    required String host,
    required int authPort,
    required int firestorePort,
    required int functionsPort,
    required int storagePort,
  }) async {
    await FirebaseAuth.instance.useAuthEmulator(host, authPort);
    FirebaseFirestore.instance.useFirestoreEmulator(host, firestorePort);
    FirebaseFunctions.instance.useFunctionsEmulator(host, functionsPort);
    await FirebaseStorage.instance.useStorageEmulator(host, storagePort);
    AppLogger.info('Connected to Firebase Emulator Suite at $host');
  }
}

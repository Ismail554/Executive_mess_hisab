import 'package:shared_preferences/shared_preferences.dart';

/// Contract for non-sensitive key-value preferences and lightweight local cache.
abstract interface class ILocalStorageService {
  String? getString(String key);
  Future<bool> setString(String key, String value);
  bool? getBool(String key);
  Future<bool> setBool(String key, bool value);
  Future<bool> remove(String key);
}

/// Preferences implementation backed by [SharedPreferences].
class LocalStorageService implements ILocalStorageService {
  const LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  Future<bool> setString(String key, String value) => _prefs.setString(key, value);

  @override
  bool? getBool(String key) => _prefs.getBool(key);

  @override
  Future<bool> setBool(String key, bool value) => _prefs.setBool(key, value);

  @override
  Future<bool> remove(String key) => _prefs.remove(key);
}

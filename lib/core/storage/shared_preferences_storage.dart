import 'package:shared_preferences/shared_preferences.dart';
import 'local_storage.dart';

// Implementation of LocalStorage using SharedPreferences
class SharedPreferencesStorage implements LocalStorage {
  SharedPreferencesStorage({
    required SharedPreferences sharedPreferences,
  }) : _sharedPreferences = sharedPreferences;

  final SharedPreferences _sharedPreferences;

  @override
  Future<bool> setString(String key, String value) async => _sharedPreferences.setString(key, value);

  @override
  String? getString(String key) => _sharedPreferences.getString(key);

  @override
  Future<bool> remove(String key) async => _sharedPreferences.remove(key);

  @override
  bool containsKey(String key) => _sharedPreferences.containsKey(key);

  @override
  Future<bool> clear() async => _sharedPreferences.clear();

  @override
  Set<String> getKeys() => _sharedPreferences.getKeys();
}

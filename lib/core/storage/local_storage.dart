// abstract interface for local storage operations
abstract interface class LocalStorage {
  Future<bool> setString(String key, String value);

  String? getString(String key);

  Future<bool> remove(String key);

  bool containsKey(String key);

  Future<bool> clear();

  Set<String> getKeys();
}

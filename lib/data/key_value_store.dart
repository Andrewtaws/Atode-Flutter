import 'package:shared_preferences/shared_preferences.dart';

/// Where Atode keeps its data: on this phone only.
abstract interface class KeyValueStore {
  String? read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

/// The phone's own app storage (SharedPreferences on Android,
/// NSUserDefaults on iOS). Cloud backup is turned off on Android.
class DeviceStore implements KeyValueStore {
  DeviceStore._(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static Future<DeviceStore> open(Set<String> keys) async => DeviceStore._(
    await SharedPreferencesWithCache.create(
      cacheOptions: SharedPreferencesWithCacheOptions(allowList: keys),
    ),
  );

  @override
  String? read(String key) => _prefs.getString(key);

  @override
  Future<void> write(String key, String value) => _prefs.setString(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}

/// Keeps everything in memory. For tests, and as a fallback.
class MemoryStore implements KeyValueStore {
  MemoryStore([Map<String, String>? values]) : values = {...?values};

  final Map<String, String> values;

  @override
  String? read(String key) => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> remove(String key) async => values.remove(key);
}

/// Small synchronous-read key/value port used for settings and the resume
/// snapshot. Production uses shared_preferences; tests use
/// [MemoryKeyValueStore].
abstract interface class KeyValueStore {
  String? getString(String key);
  int? getInt(String key);
  List<String>? getStringList(String key);
  Future<void> setString(String key, String value);
  Future<void> setInt(String key, int value);
  Future<void> setStringList(String key, List<String> value);
  Future<void> remove(String key);
}

class MemoryKeyValueStore implements KeyValueStore {
  new([Map<String, Object>? initial]) : _values = {...?initial};

  final Map<String, Object> _values;

  @override
  String? getString(String key) => _values[key] as String?;

  @override
  int? getInt(String key) => _values[key] as int?;

  @override
  List<String>? getStringList(String key) =>
      (_values[key] as List<String>?)?.toList();

  @override
  Future<void> setString(String key, String value) async =>
      _values[key] = value;

  @override
  Future<void> setInt(String key, int value) async => _values[key] = value;

  @override
  Future<void> setStringList(String key, List<String> value) async =>
      _values[key] = [...value];

  @override
  Future<void> remove(String key) async => _values.remove(key);
}

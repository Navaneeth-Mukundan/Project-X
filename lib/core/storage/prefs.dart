import 'package:hive_ce/hive.dart';

/// Tiny local key → string store for things that live only on the phone
/// (recent searches, recently viewed, starred symbols). Never throws.
abstract class PrefsStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

class InMemoryPrefs implements PrefsStore {
  final _m = <String, String>{};
  @override
  Future<String?> read(String key) async => _m[key];
  @override
  Future<void> write(String key, String value) async => _m[key] = value;
  @override
  Future<void> remove(String key) async => _m.remove(key);
}

class HivePrefs implements PrefsStore {
  Future<Box<String>>? _box;
  Future<Box<String>> get _b => _box ??= Hive.openBox<String>('x_prefs');

  @override
  Future<String?> read(String key) async {
    try {
      return (await _b).get(key);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(String key, String value) async {
    try {
      await (await _b).put(key, value);
    } catch (_) {}
  }

  @override
  Future<void> remove(String key) async {
    try {
      await (await _b).delete(key);
    } catch (_) {}
  }
}

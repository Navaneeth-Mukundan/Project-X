import 'dart:convert';
import 'package:hive_ce/hive.dart';

class CacheEntry {
  const CacheEntry(this.json, this.savedAt);
  final Map<String, dynamic> json;
  final DateTime savedAt;
}

/// Last good data per screen. Reads never throw: corrupt/missing → null.
abstract class CacheStore {
  Future<CacheEntry?> read(String key);
  Future<void> write(String key, Map<String, dynamic> json);
  Future<void> clear();
}

class InMemoryCacheStore implements CacheStore {
  final _m = <String, CacheEntry>{};
  @override
  Future<CacheEntry?> read(String key) async => _m[key];
  @override
  Future<void> write(String key, Map<String, dynamic> json) async =>
      _m[key] = CacheEntry(json, DateTime.now().toUtc());
  @override
  Future<void> clear() async => _m.clear();
}

/// Hive-backed store. Call `Hive.initFlutter()` once in main; the box opens
/// lazily on first use.
class HiveCacheStore implements CacheStore {
  static const _boxName = 'x_cache';
  Future<Box<String>>? _box;
  Future<Box<String>> get _b => _box ??= Hive.openBox<String>(_boxName);

  @override
  Future<CacheEntry?> read(String key) async {
    try {
      final raw = (await _b).get(key);
      if (raw == null) return null;
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return CacheEntry(
        m['data'] as Map<String, dynamic>,
        DateTime.parse(m['savedAt'] as String),
      );
    } catch (_) {
      return null; // corrupt entry = cache miss
    }
  }

  @override
  Future<void> write(String key, Map<String, dynamic> json) async {
    try {
      await (await _b).put(
        key,
        jsonEncode({'savedAt': DateTime.now().toUtc().toIso8601String(), 'data': json}),
      );
    } catch (_) {/* caching must never break the screen */}
  }

  @override
  Future<void> clear() async => (await _b).clear();
}

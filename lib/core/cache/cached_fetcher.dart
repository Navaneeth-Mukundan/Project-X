import '../network/api_client.dart';
import '../network/api_error.dart';
import 'cache_store.dart';

/// Data plus how fresh it is. [stale] = we could not refresh and are showing
/// the last good copy (UI shows the amber "Last updated" bar).
class Fetched<T> {
  const Fetched(this.data, this.fetchedAt, {this.stale = false});
  final T data;
  final DateTime fetchedAt;
  final bool stale;

  Fetched<T> asStale() => Fetched(data, fetchedAt, stale: true);
}

/// Rule 4: if fresh data fails, show the last good data with its time.
class CachedFetcher {
  CachedFetcher(this._api, this._cache);
  final ApiClient _api;
  final CacheStore _cache;

  Future<Fetched<T>?> cached<T>(String key, T Function(Map<String, dynamic>) parse,
      {required Duration ttl}) async {
    final e = await _cache.read(key);
    if (e == null) return null;
    try {
      final age = DateTime.now().toUtc().difference(e.savedAt);
      return Fetched(parse(e.json), e.savedAt, stale: age > ttl);
    } catch (_) {
      return null; // shape changed since it was saved
    }
  }

  /// Network first. On failure falls back to cache (stale), except 404,
  /// which means the thing does not exist.
  Future<Fetched<T>> fresh<T>(
    String key,
    String path,
    T Function(Map<String, dynamic>) parse, {
    Map<String, String>? query,
    required Duration ttl,
    ApiCancelToken? cancelToken,
  }) async {
    try {
      final json = await _api.get<Map<String, dynamic>>(path,
          query: query, parser: asJsonMap, cancelToken: cancelToken);
      final data = parse(json); // parse before caching: never save junk
      await _cache.write(key, json);
      return Fetched(data, DateTime.now().toUtc());
    } on AppException catch (e) {
      // Not-found means it does not exist; cancelled means nobody wants it.
      if (e.error == AppError.notFound || e.error == AppError.cancelled) rethrow;
      final c = await cached(key, parse, ttl: ttl);
      if (c != null) return c.asStale();
      rethrow;
    } catch (_) {
      final c = await cached(key, parse, ttl: ttl);
      if (c != null) return c.asStale();
      throw const AppException(AppError.unknown);
    }
  }
}

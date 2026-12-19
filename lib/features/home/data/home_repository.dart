import '../../../core/cache/cached_fetcher.dart';
import '../../../shared/models/home.dart';

class HomeRepository {
  HomeRepository(this._f);
  final CachedFetcher _f;
  static const _key = 'home';
  static const _ttl = Duration(minutes: 1);

  Future<Fetched<HomeData>?> cachedHome() => _f.cached(_key, HomeData.fromJson, ttl: _ttl);
  Future<Fetched<HomeData>> home() => _f.fresh(_key, '/home', HomeData.fromJson, ttl: _ttl);
}

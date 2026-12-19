import '../../../core/cache/cached_fetcher.dart';
import '../../../shared/models/search.dart';

class SearchRepository {
  SearchRepository(this._f);
  final CachedFetcher _f;

  /// Falls back to the last result for the same query if the network is down.
  Future<Fetched<List<SearchResult>>> search(String q) => _f.fresh(
        'search:${q.trim().toLowerCase()}',
        '/search',
        (j) => SearchResponse.fromJson(j).results,
        query: {'q': q.trim()},
        ttl: const Duration(minutes: 10),
      );
}

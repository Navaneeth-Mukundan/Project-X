import '../../../core/cache/cache_policy.dart';
import '../../../core/cache/cached_fetcher.dart';
import '../../../shared/models/chart.dart';
import '../../../shared/models/company.dart';

/// The only place that knows company paths and cache keys. Step 7 swaps the
/// ApiClient underneath; this file and everything above it stay the same.
class CompanyRepository {
  CompanyRepository(this._f);
  final CachedFetcher _f;

  static String _sym(String s) => s.toUpperCase();

  Future<Fetched<Company>?> cachedCompany(String symbol) =>
      _f.cached('company:${_sym(symbol)}', Company.fromJson, ttl: CachePolicy.company);

  Future<Fetched<Company>> company(String symbol) => _f.fresh(
        'company:${_sym(symbol)}', '/companies/${_sym(symbol)}', Company.fromJson,
        ttl: CachePolicy.company,
      );

  Future<Fetched<ChartData>?> cachedChart(String symbol, ChartRange r) =>
      _f.cached('chart:${_sym(symbol)}:${r.label}', ChartData.fromJson, ttl: CachePolicy.chart);

  Future<Fetched<ChartData>> chart(String symbol, ChartRange r) => _f.fresh(
        'chart:${_sym(symbol)}:${r.label}', '/companies/${_sym(symbol)}/chart', ChartData.fromJson,
        query: {'range': r.label}, ttl: CachePolicy.chart,
      );
}

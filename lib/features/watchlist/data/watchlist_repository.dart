import '../../../core/cache/cached_fetcher.dart';
import '../../../shared/models/company.dart';
import '../../../shared/models/home.dart';
import '../../../shared/models/status.dart';
import '../../company/data/company_repository.dart';

/// What the Home and Watchlist rows need to know about one starred stock.
class WatchQuote {
  const WatchQuote({
    required this.item,
    required this.flags,
    required this.fetchedAt,
    this.stale = false,
  });

  /// Symbol, name, price, % change, flag count and the why-moved line.
  final WatchItem item;

  /// The red flags marked `watch` or `bad` (what Home lists under "Red flags").
  final List<RedFlag> flags;
  final DateTime fetchedAt;
  final bool stale;
}

/// The watchlist itself lives on the phone; the numbers for each stock come
/// from the company endpoint (and its cache), so a starred stock shows exactly
/// what its Company screen shows. Step 7 can swap this for GET /watchlist
/// without touching the screens.
class WatchlistRepository {
  WatchlistRepository(this._companies);
  final CompanyRepository _companies;

  Future<WatchQuote?> cached(String symbol) async {
    final f = await _companies.cachedCompany(symbol);
    return f == null ? null : _quote(f);
  }

  /// Throws when there is neither network nor a cached copy.
  Future<WatchQuote> fresh(String symbol) async => _quote(await _companies.company(symbol));

  static WatchQuote _quote(Fetched<Company> f) {
    final c = f.data;
    final flags = [
      for (final r in c.redFlags.items)
        if (r.status == Status.watch || r.status == Status.bad) r,
    ];
    return WatchQuote(
      item: WatchItem(
        symbol: c.symbol,
        name: c.name,
        price: c.quote.price,
        changePct: c.quote.changePct,
        flags: flags.length,
        whyMovedSay: c.whyMoved?.say,
      ),
      flags: flags,
      fetchedAt: f.fetchedAt,
      stale: f.stale,
    );
  }
}

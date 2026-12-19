/// How long cached data counts as fresh (no "stale" bar, no loading flash).
abstract final class CachePolicy {
  static const company = Duration(minutes: 1);
  static const chart = Duration(minutes: 5);
}

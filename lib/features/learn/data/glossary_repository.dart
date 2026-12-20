import '../../../core/cache/cached_fetcher.dart';
import '../../../shared/models/glossary.dart';

/// The glossary changes rarely, so the saved copy counts as fresh for a week.
class GlossaryRepository {
  GlossaryRepository(this._f);
  final CachedFetcher _f;
  static const _key = 'glossary';
  static const ttl = Duration(days: 7);

  Future<Fetched<GlossaryData>?> cachedGlossary() => _f.cached(_key, GlossaryData.fromJson, ttl: ttl);
  Future<Fetched<GlossaryData>> glossary() => _f.fresh(_key, '/glossary', GlossaryData.fromJson, ttl: ttl);
}

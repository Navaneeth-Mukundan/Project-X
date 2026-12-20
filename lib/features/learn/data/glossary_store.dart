import 'package:flutter/foundation.dart';
import '../../../shared/models/glossary.dart';
import 'glossary_repository.dart';

/// All glossary terms, loaded once for the whole app. Saved copy first (so an
/// ⓘ opens instantly, even offline), then a refresh only if it is a week old.
class GlossaryStore extends ChangeNotifier {
  GlossaryStore(this._repo);
  final GlossaryRepository _repo;

  List<GlossaryTerm> terms = const [];
  bool loading = false;
  Object? error;
  Future<void>? _inflight;

  bool get loaded => terms.isNotEmpty;

  /// Safe to call often: concurrent calls share one load, and a loaded
  /// glossary is not fetched again unless [force] is set.
  Future<void> load({bool force = false}) {
    if (loaded && !force) return Future.value();
    return _inflight ??= _load().whenComplete(() => _inflight = null);
  }

  Future<void> _load() async {
    // Callers are often mid-build (initState): notify after the frame.
    await Future<void>.value();
    loading = true;
    error = null;
    notifyListeners();
    try {
      final cached = await _repo.cachedGlossary();
      if (cached != null && cached.data.terms.isNotEmpty) {
        terms = cached.data.terms;
        notifyListeners();
        if (!cached.stale) return;
      }
      terms = (await _repo.glossary()).data.terms;
    } catch (e) {
      error = e; // keep whatever we already had
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  GlossaryTerm? find(String name) => terms.find(name);
}

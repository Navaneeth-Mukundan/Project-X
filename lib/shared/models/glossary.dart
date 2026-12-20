import 'package:freezed_annotation/freezed_annotation.dart';

part 'glossary.freezed.dart';
part 'glossary.g.dart';

/// One glossary term: a one-line meaning, a worked example with real-looking
/// numbers, and where the person meets it in the app.
@freezed
abstract class GlossaryTerm with _$GlossaryTerm {
  const factory GlossaryTerm({
    required String key,
    required String term,
    required String meaning,
    required String example,
    @JsonKey(name: 'where') @Default('') String seenIn,
    @Default([]) List<String> aliases,
  }) = _GlossaryTerm;
  factory GlossaryTerm.fromJson(Map<String, dynamic> json) => _$GlossaryTermFromJson(json);
}

/// `GET /glossary`.
@freezed
abstract class GlossaryData with _$GlossaryData {
  const factory GlossaryData({@Default([]) List<GlossaryTerm> terms}) = _GlossaryData;
  factory GlossaryData.fromJson(Map<String, dynamic> json) => _$GlossaryDataFromJson(json);
}

/// Lower-case, letters and digits only: "P/E ratio" and "pe ratio" match.
String glossaryNorm(String s) => s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

extension GlossaryLookup on Iterable<GlossaryTerm> {
  /// The term whose name, key or alias is [name], ignoring case and symbols.
  GlossaryTerm? find(String name) {
    final n = glossaryNorm(name);
    if (n.isEmpty) return null;
    for (final t in this) {
      if (glossaryNorm(t.term) == n || glossaryNorm(t.key) == n || t.aliases.any((a) => glossaryNorm(a) == n)) {
        return t;
      }
    }
    return null;
  }

  /// Terms matching a search box: name, alias or meaning contains the query.
  List<GlossaryTerm> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return toList();
    final qn = glossaryNorm(q);
    bool named(GlossaryTerm t) =>
        t.term.toLowerCase().contains(q) ||
        (qn.isNotEmpty && (glossaryNorm(t.term).contains(qn) || t.aliases.any((a) => glossaryNorm(a).contains(qn))));
    final byName = where(named).toList();
    final byMeaning = where((t) => !named(t) && t.meaning.toLowerCase().contains(q));
    return [...byName, ...byMeaning];
  }
}

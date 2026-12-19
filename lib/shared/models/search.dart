import 'package:freezed_annotation/freezed_annotation.dart';
import 'metric.dart';

part 'search.freezed.dart';
part 'search.g.dart';

@freezed
abstract class SearchResult with _$SearchResult {
  const factory SearchResult({
    required String symbol,
    required String name,
    @Default('NSE') String exchange,
    @Default('') String sector,
    // Only sent in /home mostSearched; plain /search results omit it.
    Metric? changePct,
  }) = _SearchResult;
  factory SearchResult.fromJson(Map<String, dynamic> json) => _$SearchResultFromJson(json);
}

@freezed
abstract class SearchResponse with _$SearchResponse {
  const factory SearchResponse({@Default([]) List<SearchResult> results}) = _SearchResponse;
  factory SearchResponse.fromJson(Map<String, dynamic> json) => _$SearchResponseFromJson(json);
}

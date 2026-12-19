import 'package:freezed_annotation/freezed_annotation.dart';
import 'company.dart';
import 'metric.dart';
import 'search.dart';

part 'home.freezed.dart';
part 'home.g.dart';

@freezed
abstract class HomeUser with _$HomeUser {
  const factory HomeUser({@Default('') String firstName, @Default(0) int unreadAlerts}) = _HomeUser;
  factory HomeUser.fromJson(Map<String, dynamic> json) => _$HomeUserFromJson(json);
}

@freezed
abstract class IndexQuote with _$IndexQuote {
  const factory IndexQuote({
    required String key,
    required String name,
    required Metric price,
    required Metric changePct,
  }) = _IndexQuote;
  factory IndexQuote.fromJson(Map<String, dynamic> json) => _$IndexQuoteFromJson(json);
}

@freezed
abstract class WatchItem with _$WatchItem {
  const factory WatchItem({
    required String symbol,
    required String name,
    required Metric price,
    required Metric changePct,
    @Default(0) int flags,
    String? whyMovedSay,
  }) = _WatchItem;
  factory WatchItem.fromJson(Map<String, dynamic> json) => _$WatchItemFromJson(json);
}

/// A red flag on a stock in the user's watchlist.
@freezed
abstract class FlaggedStock with _$FlaggedStock {
  const factory FlaggedStock({
    required String symbol,
    required String name,
    required RedFlag flag,
  }) = _FlaggedStock;
  factory FlaggedStock.fromJson(Map<String, dynamic> json) => _$FlaggedStockFromJson(json);
}

@freezed
abstract class HomeData with _$HomeData {
  const factory HomeData({
    @Default(HomeUser()) HomeUser user,
    @Default([]) List<IndexQuote> indices,
    @Default([]) List<WatchItem> watchlist,
    @Default([]) List<FlaggedStock> redFlags,
    @Default([]) List<SearchResult> mostSearched,
    required Meta meta,
  }) = _HomeData;
  factory HomeData.fromJson(Map<String, dynamic> json) => _$HomeDataFromJson(json);
}

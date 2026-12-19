import 'package:freezed_annotation/freezed_annotation.dart';
import 'metric.dart';
import 'status.dart';

part 'company.freezed.dart';
part 'company.g.dart';

@freezed
abstract class Quote with _$Quote {
  const factory Quote({
    required Metric price,
    required Metric change,
    required Metric changePct,
    @Default(15) int delayMinutes,
  }) = _Quote;
  factory Quote.fromJson(Map<String, dynamic> json) => _$QuoteFromJson(json);
}

@freezed
abstract class WhyMoved with _$WhyMoved {
  const factory WhyMoved({
    required String say,
    @Default('') String source,
    required DateTime asOf,
    String? link,
  }) = _WhyMoved;
  factory WhyMoved.fromJson(Map<String, dynamic> json) => _$WhyMovedFromJson(json);
}

/// One health card. The backend sends `key` = profit | debt | valuation |
/// dividends; the union is picked from it. An unrecognised key falls back to
/// [HealthCard.unknown] so a new card type never crashes the screen.
///
/// The Dart field is `id` (JSON `key`) because `key` is the union key.
@Freezed(unionKey: 'key', fallbackUnion: 'unknown')
sealed class HealthCard with _$HealthCard {
  @FreezedUnionValue('profit')
  const factory HealthCard.profit({
    @JsonKey(name: 'key', includeToJson: false) required String id,
    required String title,
    @StatusConverter() required Status status,
    required String say,
    required Metric metric,
    @Default([]) List<double> spark,
  }) = ProfitCard;

  @FreezedUnionValue('debt')
  const factory HealthCard.debt({
    @JsonKey(name: 'key', includeToJson: false) required String id,
    required String title,
    @StatusConverter() required Status status,
    required String say,
    required Metric metric,
    @Default(0) double gauge,
  }) = DebtCard;

  @FreezedUnionValue('valuation')
  const factory HealthCard.valuation({
    @JsonKey(name: 'key', includeToJson: false) required String id,
    required String title,
    @StatusConverter() required Status status,
    required String say,
    required Metric metric,
    @Default(0) double gauge,
    double? peerMark,
  }) = ValuationCard;

  @FreezedUnionValue('dividends')
  const factory HealthCard.dividends({
    @JsonKey(name: 'key', includeToJson: false) required String id,
    required String title,
    @StatusConverter() required Status status,
    required String say,
    required Metric metric,
    @Default([]) List<bool> streak,
  }) = DividendsCard;

  const factory HealthCard.unknown({
    @JsonKey(name: 'key', includeToJson: false) required String id,
    required String title,
    @StatusConverter() required Status status,
    required String say,
    required Metric metric,
  }) = UnknownCard;

  factory HealthCard.fromJson(Map<String, dynamic> json) => _$HealthCardFromJson(json);
}

@freezed
abstract class RedFlag with _$RedFlag {
  const factory RedFlag({
    required String key,
    required String title,
    @StatusConverter() required Status status,
    @Default('—') String display,
  }) = _RedFlag;
  factory RedFlag.fromJson(Map<String, dynamic> json) => _$RedFlagFromJson(json);
}

@freezed
abstract class RedFlags with _$RedFlags {
  const factory RedFlags({
    @Default('') String summary,
    @Default([]) List<RedFlag> items,
  }) = _RedFlags;
  factory RedFlags.fromJson(Map<String, dynamic> json) => _$RedFlagsFromJson(json);
}

@freezed
abstract class RevenueSlice with _$RevenueSlice {
  const factory RevenueSlice({required String label, required double pct}) = _RevenueSlice;
  factory RevenueSlice.fromJson(Map<String, dynamic> json) => _$RevenueSliceFromJson(json);
}

@freezed
abstract class About with _$About {
  const factory About({
    @Default('') String say,
    @Default([]) List<RevenueSlice> revenueSplit,
  }) = _About;
  factory About.fromJson(Map<String, dynamic> json) => _$AboutFromJson(json);
}

@freezed
abstract class Meta with _$Meta {
  const factory Meta({
    required DateTime generatedAt,
    @Default('') String dataDelay,
  }) = _Meta;
  factory Meta.fromJson(Map<String, dynamic> json) => _$MetaFromJson(json);
}

@freezed
abstract class Company with _$Company {
  const factory Company({
    required String symbol,
    required String name,
    @Default('NSE') String exchange,
    @Default('') String sector,
    @Default('') String capSize,
    required Quote quote,
    WhyMoved? whyMoved,
    @Default([]) List<HealthCard> health,
    @Default(RedFlags()) RedFlags redFlags,
    @Default(About()) About about,
    required Meta meta,
  }) = _Company;
  factory Company.fromJson(Map<String, dynamic> json) => _$CompanyFromJson(json);
}

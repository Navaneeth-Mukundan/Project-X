import 'package:freezed_annotation/freezed_annotation.dart';

part 'metric.freezed.dart';
part 'metric.g.dart';

enum MetricUnit {
  inr, inrCr, pct, x, count;

  static MetricUnit parse(String? s) => switch (s) {
        'INR' => inr,
        'INR_CR' => inrCr,
        'pct' => pct,
        'x' => x,
        _ => count,
      };

  String get wire => switch (this) {
        inr => 'INR',
        inrCr => 'INR_CR',
        pct => 'pct',
        x => 'x',
        count => 'count',
      };
}

class MetricUnitConverter implements JsonConverter<MetricUnit, String?> {
  const MetricUnitConverter();
  @override
  MetricUnit fromJson(String? json) => MetricUnit.parse(json);
  @override
  String toJson(MetricUnit object) => object.wire;
}

/// Every number from the backend. Never a bare number: always source + asOf.
/// `value == null` means "we don't have it" (never a fake 0).
@freezed
abstract class Metric with _$Metric {
  const factory Metric({
    double? value,
    @MetricUnitConverter() required MetricUnit unit,
    @Default('—') String display,
    String? basis,
    @Default('') String source,
    required DateTime asOf,
  }) = _Metric;

  factory Metric.fromJson(Map<String, dynamic> json) => _$MetricFromJson(json);
}

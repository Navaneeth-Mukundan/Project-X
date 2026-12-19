import 'package:freezed_annotation/freezed_annotation.dart';
import 'status.dart';

part 'chart.freezed.dart';
part 'chart.g.dart';

enum ChartRange {
  d1('1D'), w1('1W'), m1('1M'), y1('1Y'), y5('5Y');

  const ChartRange(this.label);
  final String label;

  static ChartRange fromLabel(String l) =>
      ChartRange.values.firstWhere((r) => r.label == l, orElse: () => ChartRange.y1);
}

@freezed
abstract class ChartPoint with _$ChartPoint {
  const factory ChartPoint(DateTime t, double c) = _ChartPoint;
  factory ChartPoint.fromJson(Map<String, dynamic> json) => _$ChartPointFromJson(json);
}

@freezed
abstract class ChartData with _$ChartData {
  const factory ChartData({
    required String symbol,
    required String range,
    @Default('1d') String interval,
    @Default([]) List<ChartPoint> points,
    @Default(0) double changePct,
    @StatusConverter() @Default(Status.neutral) Status status,
    @Default('') String source,
    required DateTime asOf,
  }) = _ChartData;

  factory ChartData.fromJson(Map<String, dynamic> json) => _$ChartDataFromJson(json);
}

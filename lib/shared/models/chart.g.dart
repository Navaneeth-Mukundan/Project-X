// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chart.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChartPoint _$ChartPointFromJson(Map<String, dynamic> json) => _ChartPoint(
  DateTime.parse(json['t'] as String),
  (json['c'] as num).toDouble(),
);

Map<String, dynamic> _$ChartPointToJson(_ChartPoint instance) =>
    <String, dynamic>{'t': instance.t.toIso8601String(), 'c': instance.c};

_ChartData _$ChartDataFromJson(Map<String, dynamic> json) => _ChartData(
  symbol: json['symbol'] as String,
  range: json['range'] as String,
  interval: json['interval'] as String? ?? '1d',
  points:
      (json['points'] as List<dynamic>?)
          ?.map((e) => ChartPoint.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  changePct: (json['changePct'] as num?)?.toDouble() ?? 0,
  status: json['status'] == null
      ? Status.neutral
      : const StatusConverter().fromJson(json['status'] as String?),
  source: json['source'] as String? ?? '',
  asOf: DateTime.parse(json['asOf'] as String),
);

Map<String, dynamic> _$ChartDataToJson(_ChartData instance) =>
    <String, dynamic>{
      'symbol': instance.symbol,
      'range': instance.range,
      'interval': instance.interval,
      'points': instance.points,
      'changePct': instance.changePct,
      'status': const StatusConverter().toJson(instance.status),
      'source': instance.source,
      'asOf': instance.asOf.toIso8601String(),
    };

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'metric.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Metric _$MetricFromJson(Map<String, dynamic> json) => _Metric(
  value: (json['value'] as num?)?.toDouble(),
  unit: const MetricUnitConverter().fromJson(json['unit'] as String?),
  display: json['display'] as String? ?? '—',
  basis: json['basis'] as String?,
  source: json['source'] as String? ?? '',
  asOf: DateTime.parse(json['asOf'] as String),
);

Map<String, dynamic> _$MetricToJson(_Metric instance) => <String, dynamic>{
  'value': instance.value,
  'unit': const MetricUnitConverter().toJson(instance.unit),
  'display': instance.display,
  'basis': instance.basis,
  'source': instance.source,
  'asOf': instance.asOf.toIso8601String(),
};

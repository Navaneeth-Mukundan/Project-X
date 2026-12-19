// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alerts.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PriceAlert _$PriceAlertFromJson(Map<String, dynamic> json) => _PriceAlert(
  id: json['id'] as String,
  symbol: json['symbol'] as String,
  name: json['name'] as String? ?? '',
  type: $enumDecode(_$AlertTypeEnumMap, json['type']),
  value: (json['value'] as num?)?.toDouble(),
  active: json['active'] as bool? ?? true,
  createdAt: DateTime.parse(json['createdAt'] as String),
  firedAt: json['firedAt'] == null
      ? null
      : DateTime.parse(json['firedAt'] as String),
  firedNote: json['firedNote'] as String?,
);

Map<String, dynamic> _$PriceAlertToJson(_PriceAlert instance) =>
    <String, dynamic>{
      'id': instance.id,
      'symbol': instance.symbol,
      'name': instance.name,
      'type': _$AlertTypeEnumMap[instance.type]!,
      'value': instance.value,
      'active': instance.active,
      'createdAt': instance.createdAt.toIso8601String(),
      'firedAt': instance.firedAt?.toIso8601String(),
      'firedNote': instance.firedNote,
    };

const _$AlertTypeEnumMap = {
  AlertType.priceAbove: 'priceAbove',
  AlertType.priceBelow: 'priceBelow',
  AlertType.redFlag: 'redFlag',
  AlertType.results: 'results',
};

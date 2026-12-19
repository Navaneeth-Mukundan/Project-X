// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_HomeUser _$HomeUserFromJson(Map<String, dynamic> json) => _HomeUser(
  firstName: json['firstName'] as String? ?? '',
  unreadAlerts: (json['unreadAlerts'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$HomeUserToJson(_HomeUser instance) => <String, dynamic>{
  'firstName': instance.firstName,
  'unreadAlerts': instance.unreadAlerts,
};

_IndexQuote _$IndexQuoteFromJson(Map<String, dynamic> json) => _IndexQuote(
  key: json['key'] as String,
  name: json['name'] as String,
  price: Metric.fromJson(json['price'] as Map<String, dynamic>),
  changePct: Metric.fromJson(json['changePct'] as Map<String, dynamic>),
);

Map<String, dynamic> _$IndexQuoteToJson(_IndexQuote instance) =>
    <String, dynamic>{
      'key': instance.key,
      'name': instance.name,
      'price': instance.price,
      'changePct': instance.changePct,
    };

_WatchItem _$WatchItemFromJson(Map<String, dynamic> json) => _WatchItem(
  symbol: json['symbol'] as String,
  name: json['name'] as String,
  price: Metric.fromJson(json['price'] as Map<String, dynamic>),
  changePct: Metric.fromJson(json['changePct'] as Map<String, dynamic>),
  flags: (json['flags'] as num?)?.toInt() ?? 0,
  whyMovedSay: json['whyMovedSay'] as String?,
);

Map<String, dynamic> _$WatchItemToJson(_WatchItem instance) =>
    <String, dynamic>{
      'symbol': instance.symbol,
      'name': instance.name,
      'price': instance.price,
      'changePct': instance.changePct,
      'flags': instance.flags,
      'whyMovedSay': instance.whyMovedSay,
    };

_FlaggedStock _$FlaggedStockFromJson(Map<String, dynamic> json) =>
    _FlaggedStock(
      symbol: json['symbol'] as String,
      name: json['name'] as String,
      flag: RedFlag.fromJson(json['flag'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$FlaggedStockToJson(_FlaggedStock instance) =>
    <String, dynamic>{
      'symbol': instance.symbol,
      'name': instance.name,
      'flag': instance.flag,
    };

_HomeData _$HomeDataFromJson(Map<String, dynamic> json) => _HomeData(
  user: json['user'] == null
      ? const HomeUser()
      : HomeUser.fromJson(json['user'] as Map<String, dynamic>),
  indices:
      (json['indices'] as List<dynamic>?)
          ?.map((e) => IndexQuote.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  watchlist:
      (json['watchlist'] as List<dynamic>?)
          ?.map((e) => WatchItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  redFlags:
      (json['redFlags'] as List<dynamic>?)
          ?.map((e) => FlaggedStock.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  mostSearched:
      (json['mostSearched'] as List<dynamic>?)
          ?.map((e) => SearchResult.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  meta: Meta.fromJson(json['meta'] as Map<String, dynamic>),
);

Map<String, dynamic> _$HomeDataToJson(_HomeData instance) => <String, dynamic>{
  'user': instance.user,
  'indices': instance.indices,
  'watchlist': instance.watchlist,
  'redFlags': instance.redFlags,
  'mostSearched': instance.mostSearched,
  'meta': instance.meta,
};

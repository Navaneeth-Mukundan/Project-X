// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'company.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Quote _$QuoteFromJson(Map<String, dynamic> json) => _Quote(
  price: Metric.fromJson(json['price'] as Map<String, dynamic>),
  change: Metric.fromJson(json['change'] as Map<String, dynamic>),
  changePct: Metric.fromJson(json['changePct'] as Map<String, dynamic>),
  delayMinutes: (json['delayMinutes'] as num?)?.toInt() ?? 15,
);

Map<String, dynamic> _$QuoteToJson(_Quote instance) => <String, dynamic>{
  'price': instance.price,
  'change': instance.change,
  'changePct': instance.changePct,
  'delayMinutes': instance.delayMinutes,
};

_WhyMoved _$WhyMovedFromJson(Map<String, dynamic> json) => _WhyMoved(
  say: json['say'] as String,
  source: json['source'] as String? ?? '',
  asOf: DateTime.parse(json['asOf'] as String),
  link: json['link'] as String?,
);

Map<String, dynamic> _$WhyMovedToJson(_WhyMoved instance) => <String, dynamic>{
  'say': instance.say,
  'source': instance.source,
  'asOf': instance.asOf.toIso8601String(),
  'link': instance.link,
};

ProfitCard _$ProfitCardFromJson(Map<String, dynamic> json) => ProfitCard(
  id: json['key'] as String,
  title: json['title'] as String,
  status: const StatusConverter().fromJson(json['status'] as String?),
  say: json['say'] as String,
  metric: Metric.fromJson(json['metric'] as Map<String, dynamic>),
  spark:
      (json['spark'] as List<dynamic>?)
          ?.map((e) => (e as num).toDouble())
          .toList() ??
      const [],
  $type: json['key'] as String?,
);

Map<String, dynamic> _$ProfitCardToJson(ProfitCard instance) =>
    <String, dynamic>{
      'title': instance.title,
      'status': const StatusConverter().toJson(instance.status),
      'say': instance.say,
      'metric': instance.metric,
      'spark': instance.spark,
      'key': instance.$type,
    };

DebtCard _$DebtCardFromJson(Map<String, dynamic> json) => DebtCard(
  id: json['key'] as String,
  title: json['title'] as String,
  status: const StatusConverter().fromJson(json['status'] as String?),
  say: json['say'] as String,
  metric: Metric.fromJson(json['metric'] as Map<String, dynamic>),
  gauge: (json['gauge'] as num?)?.toDouble() ?? 0,
  $type: json['key'] as String?,
);

Map<String, dynamic> _$DebtCardToJson(DebtCard instance) => <String, dynamic>{
  'title': instance.title,
  'status': const StatusConverter().toJson(instance.status),
  'say': instance.say,
  'metric': instance.metric,
  'gauge': instance.gauge,
  'key': instance.$type,
};

ValuationCard _$ValuationCardFromJson(Map<String, dynamic> json) =>
    ValuationCard(
      id: json['key'] as String,
      title: json['title'] as String,
      status: const StatusConverter().fromJson(json['status'] as String?),
      say: json['say'] as String,
      metric: Metric.fromJson(json['metric'] as Map<String, dynamic>),
      gauge: (json['gauge'] as num?)?.toDouble() ?? 0,
      peerMark: (json['peerMark'] as num?)?.toDouble(),
      $type: json['key'] as String?,
    );

Map<String, dynamic> _$ValuationCardToJson(ValuationCard instance) =>
    <String, dynamic>{
      'title': instance.title,
      'status': const StatusConverter().toJson(instance.status),
      'say': instance.say,
      'metric': instance.metric,
      'gauge': instance.gauge,
      'peerMark': instance.peerMark,
      'key': instance.$type,
    };

DividendsCard _$DividendsCardFromJson(Map<String, dynamic> json) =>
    DividendsCard(
      id: json['key'] as String,
      title: json['title'] as String,
      status: const StatusConverter().fromJson(json['status'] as String?),
      say: json['say'] as String,
      metric: Metric.fromJson(json['metric'] as Map<String, dynamic>),
      streak:
          (json['streak'] as List<dynamic>?)?.map((e) => e as bool).toList() ??
          const [],
      $type: json['key'] as String?,
    );

Map<String, dynamic> _$DividendsCardToJson(DividendsCard instance) =>
    <String, dynamic>{
      'title': instance.title,
      'status': const StatusConverter().toJson(instance.status),
      'say': instance.say,
      'metric': instance.metric,
      'streak': instance.streak,
      'key': instance.$type,
    };

UnknownCard _$UnknownCardFromJson(Map<String, dynamic> json) => UnknownCard(
  id: json['key'] as String,
  title: json['title'] as String,
  status: const StatusConverter().fromJson(json['status'] as String?),
  say: json['say'] as String,
  metric: Metric.fromJson(json['metric'] as Map<String, dynamic>),
  $type: json['key'] as String?,
);

Map<String, dynamic> _$UnknownCardToJson(UnknownCard instance) =>
    <String, dynamic>{
      'title': instance.title,
      'status': const StatusConverter().toJson(instance.status),
      'say': instance.say,
      'metric': instance.metric,
      'key': instance.$type,
    };

_RedFlag _$RedFlagFromJson(Map<String, dynamic> json) => _RedFlag(
  key: json['key'] as String,
  title: json['title'] as String,
  status: const StatusConverter().fromJson(json['status'] as String?),
  display: json['display'] as String? ?? '—',
);

Map<String, dynamic> _$RedFlagToJson(_RedFlag instance) => <String, dynamic>{
  'key': instance.key,
  'title': instance.title,
  'status': const StatusConverter().toJson(instance.status),
  'display': instance.display,
};

_RedFlags _$RedFlagsFromJson(Map<String, dynamic> json) => _RedFlags(
  summary: json['summary'] as String? ?? '',
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => RedFlag.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$RedFlagsToJson(_RedFlags instance) => <String, dynamic>{
  'summary': instance.summary,
  'items': instance.items,
};

_RevenueSlice _$RevenueSliceFromJson(Map<String, dynamic> json) =>
    _RevenueSlice(
      label: json['label'] as String,
      pct: (json['pct'] as num).toDouble(),
    );

Map<String, dynamic> _$RevenueSliceToJson(_RevenueSlice instance) =>
    <String, dynamic>{'label': instance.label, 'pct': instance.pct};

_About _$AboutFromJson(Map<String, dynamic> json) => _About(
  say: json['say'] as String? ?? '',
  revenueSplit:
      (json['revenueSplit'] as List<dynamic>?)
          ?.map((e) => RevenueSlice.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$AboutToJson(_About instance) => <String, dynamic>{
  'say': instance.say,
  'revenueSplit': instance.revenueSplit,
};

_Meta _$MetaFromJson(Map<String, dynamic> json) => _Meta(
  generatedAt: DateTime.parse(json['generatedAt'] as String),
  dataDelay: json['dataDelay'] as String? ?? '',
);

Map<String, dynamic> _$MetaToJson(_Meta instance) => <String, dynamic>{
  'generatedAt': instance.generatedAt.toIso8601String(),
  'dataDelay': instance.dataDelay,
};

_Company _$CompanyFromJson(Map<String, dynamic> json) => _Company(
  symbol: json['symbol'] as String,
  name: json['name'] as String,
  exchange: json['exchange'] as String? ?? 'NSE',
  sector: json['sector'] as String? ?? '',
  capSize: json['capSize'] as String? ?? '',
  quote: Quote.fromJson(json['quote'] as Map<String, dynamic>),
  whyMoved: json['whyMoved'] == null
      ? null
      : WhyMoved.fromJson(json['whyMoved'] as Map<String, dynamic>),
  health:
      (json['health'] as List<dynamic>?)
          ?.map((e) => HealthCard.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  redFlags: json['redFlags'] == null
      ? const RedFlags()
      : RedFlags.fromJson(json['redFlags'] as Map<String, dynamic>),
  about: json['about'] == null
      ? const About()
      : About.fromJson(json['about'] as Map<String, dynamic>),
  meta: Meta.fromJson(json['meta'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CompanyToJson(_Company instance) => <String, dynamic>{
  'symbol': instance.symbol,
  'name': instance.name,
  'exchange': instance.exchange,
  'sector': instance.sector,
  'capSize': instance.capSize,
  'quote': instance.quote,
  'whyMoved': instance.whyMoved,
  'health': instance.health,
  'redFlags': instance.redFlags,
  'about': instance.about,
  'meta': instance.meta,
};

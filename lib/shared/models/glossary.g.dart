// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'glossary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GlossaryTerm _$GlossaryTermFromJson(Map<String, dynamic> json) =>
    _GlossaryTerm(
      key: json['key'] as String,
      term: json['term'] as String,
      meaning: json['meaning'] as String,
      example: json['example'] as String,
      seenIn: json['where'] as String? ?? '',
      aliases:
          (json['aliases'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
    );

Map<String, dynamic> _$GlossaryTermToJson(_GlossaryTerm instance) =>
    <String, dynamic>{
      'key': instance.key,
      'term': instance.term,
      'meaning': instance.meaning,
      'example': instance.example,
      'where': instance.seenIn,
      'aliases': instance.aliases,
    };

_GlossaryData _$GlossaryDataFromJson(Map<String, dynamic> json) =>
    _GlossaryData(
      terms:
          (json['terms'] as List<dynamic>?)
              ?.map((e) => GlossaryTerm.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$GlossaryDataToJson(_GlossaryData instance) =>
    <String, dynamic>{'terms': instance.terms};

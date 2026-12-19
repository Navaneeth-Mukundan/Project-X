import 'package:json_annotation/json_annotation.dart';
import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';

enum Status {
  good, watch, bad, neutral;

  static Status parse(String? s) => Status.values.firstWhere(
        (e) => e.name == s,
        orElse: () => Status.neutral,
      );

  Color get fg => switch (this) {
        good => XColors.good,
        watch => XColors.watch,
        bad => XColors.bad,
        neutral => XColors.textMuted,
      };

  Color get bg => switch (this) {
        good => XColors.goodBg,
        watch => XColors.watchBg,
        bad => XColors.badBg,
        neutral => XColors.surface2,
      };

  /// Words alongside color so status is never color-only.
  String get word => switch (this) {
        good => 'Healthy',
        watch => 'Watch',
        bad => 'Red flag',
        neutral => 'No data',
      };
}

/// Tolerant JSON converter: unknown/missing → neutral, never a crash.
class StatusConverter implements JsonConverter<Status, String?> {
  const StatusConverter();
  @override
  Status fromJson(String? json) => Status.parse(json);
  @override
  String toJson(Status object) => object.name;
}

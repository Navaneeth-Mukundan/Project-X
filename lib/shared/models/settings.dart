import 'package:flutter/material.dart' show TimeOfDay;
import 'chart.dart';

/// Which kinds of push the person wants, and when to keep quiet.
/// Matches `prefs` in `GET/PATCH /me`. Times are "HH:mm" in IST.
class NotificationPrefs {
  const NotificationPrefs({
    this.priceAlerts = true,
    this.redFlags = true,
    this.results = true,
    this.updates = true,
    this.quietFrom,
    this.quietTo,
  });

  final bool priceAlerts, redFlags, results, updates;
  final TimeOfDay? quietFrom, quietTo;

  bool get quietOn => quietFrom != null && quietTo != null;

  NotificationPrefs copyWith({
    bool? priceAlerts,
    bool? redFlags,
    bool? results,
    bool? updates,
    TimeOfDay? quietFrom,
    TimeOfDay? quietTo,
    bool clearQuiet = false,
  }) =>
      NotificationPrefs(
        priceAlerts: priceAlerts ?? this.priceAlerts,
        redFlags: redFlags ?? this.redFlags,
        results: results ?? this.results,
        updates: updates ?? this.updates,
        quietFrom: clearQuiet ? null : (quietFrom ?? this.quietFrom),
        quietTo: clearQuiet ? null : (quietTo ?? this.quietTo),
      );

  static String? _fmt(TimeOfDay? t) =>
      t == null ? null : '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  static TimeOfDay? _parse(Object? s) {
    if (s is! String) return null;
    final p = s.split(':');
    if (p.length != 2) return null;
    final h = int.tryParse(p[0]), m = int.tryParse(p[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) return null;
    return TimeOfDay(hour: h, minute: m);
  }

  Map<String, dynamic> toJson() => {
        'priceAlerts': priceAlerts,
        'redFlags': redFlags,
        'results': results,
        'updates': updates,
        'quietFrom': _fmt(quietFrom),
        'quietTo': _fmt(quietTo),
      };

  factory NotificationPrefs.fromJson(Map<String, dynamic> j) => NotificationPrefs(
        priceAlerts: j['priceAlerts'] as bool? ?? true,
        redFlags: j['redFlags'] as bool? ?? true,
        results: j['results'] as bool? ?? true,
        updates: j['updates'] as bool? ?? true,
        quietFrom: _parse(j['quietFrom']),
        quietTo: _parse(j['quietTo']),
      );

  @override
  bool operator ==(Object other) =>
      other is NotificationPrefs && _fmt(quietFrom) == _fmt(other.quietFrom) && _fmt(quietTo) == _fmt(other.quietTo) &&
      priceAlerts == other.priceAlerts && redFlags == other.redFlags && results == other.results && updates == other.updates;

  @override
  int get hashCode => Object.hash(priceAlerts, redFlags, results, updates, _fmt(quietFrom), _fmt(quietTo));
}

/// How big money numbers are written: ₹7,20,000 Cr or ₹7.2 Lakh Cr.
enum NumberFormatPref {
  crore('₹ Cr'),
  lakhCrore('₹ Lakh Cr');

  const NumberFormatPref(this.label);
  final String label;
}

/// Look-and-feel choices kept on the phone.
class AppPreferences {
  const AppPreferences({this.chartRange = ChartRange.y1, this.numberFormat = NumberFormatPref.crore});
  final ChartRange chartRange;
  final NumberFormatPref numberFormat;

  AppPreferences copyWith({ChartRange? chartRange, NumberFormatPref? numberFormat}) =>
      AppPreferences(chartRange: chartRange ?? this.chartRange, numberFormat: numberFormat ?? this.numberFormat);

  Map<String, dynamic> toJson() => {'chartRange': chartRange.label, 'numberFormat': numberFormat.name};

  factory AppPreferences.fromJson(Map<String, dynamic> j) => AppPreferences(
        chartRange: ChartRange.fromLabel(j['chartRange'] as String? ?? ''),
        numberFormat: NumberFormatPref.values.firstWhere(
          (e) => e.name == j['numberFormat'],
          orElse: () => NumberFormatPref.crore,
        ),
      );
}

import 'package:flutter/material.dart';
import '../../../core/widgets/widgets.dart';
import '../../../shared/models/company.dart';

/// Maps a typed [HealthCard] to its picture. `large` is for the detail sheet.
class HealthVisual extends StatelessWidget {
  const HealthVisual({super.key, required this.card, this.large = false});
  final HealthCard card;
  final bool large;

  @override
  Widget build(BuildContext context) => switch (card) {
        ProfitCard c => SparkBars(values: c.spark, status: c.status, height: large ? 96 : 40),
        DebtCard c => GaugeBar(value: c.gauge, status: c.status),
        ValuationCard c =>
          GaugeBar(value: c.gauge, peerMark: c.peerMark, status: c.status, asDot: true),
        DividendsCard c => StreakDots(streak: c.streak, status: c.status),
        UnknownCard() => const SizedBox.shrink(),
      };

  static bool hasVisual(HealthCard c) => c is! UnknownCard;
}

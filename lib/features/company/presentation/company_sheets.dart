import 'package:flutter/material.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../shared/models/company.dart';
import '../domain/red_flag_copy.dart';
import 'health_visual.dart';

class _Block extends StatelessWidget {
  const _Block(this.title, this.child);
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: XSpace.s20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title.toUpperCase(), style: XText.overline.copyWith(color: XColors.textFaint)),
          const SizedBox(height: XSpace.s6),
          child,
        ]),
      );
}

void showHealthSheet(BuildContext context, HealthCard card) {
  final m = card.metric;
  XBottomSheet.show(
    context,
    title: card.title,
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Flexible(child: MetricText(m, style: XText.displayM)),
        const SizedBox(width: XSpace.s12),
        StatusPill(status: card.status),
      ]),
      const SizedBox(height: XSpace.s16),
      HealthVisual(card: card, large: true),
      _Block('What this means', Text(card.say, style: XText.body)),
      _Block(
        'How we calculate it',
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (m.basis != null) Text('Basis: ${m.basis}', style: XText.body),
          Text('Source: ${m.source}', style: XText.body),
          Text('Updated ${formatTimeIst(m.asOf)}', style: XText.body),
        ]),
      ),
      Row(children: [
        Text('What is ${glossaryTermFor(card.id)}?', style: XText.label.copyWith(color: XColors.info)),
        InfoDot(term: glossaryTermFor(card.id)),
      ]),
    ]),
  );
}

void showRedFlagSheet(BuildContext context, RedFlag flag, Company company) {
  final copy = redFlagCopy(flag.key);
  XBottomSheet.show(
    context,
    title: flag.title,
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        StatusIcon(status: flag.status),
        const SizedBox(width: XSpace.s12),
        Expanded(child: Text(flag.display, style: XText.number)),
        StatusPill(status: flag.status),
      ]),
      _Block('What it is', Text(copy.what, style: XText.body)),
      _Block('Why it matters', Text(copy.why, style: XText.body)),
      _Block(
        'Source',
        Text('NSE filings · checked ${formatTimeIst(company.meta.generatedAt)}', style: XText.body),
      ),
    ]),
  );
}

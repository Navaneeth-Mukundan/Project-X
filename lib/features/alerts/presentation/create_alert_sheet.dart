import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/widgets.dart';
import '../../../shared/models/alerts.dart';
import '../../../shared/stores/alerts_store.dart';
import '../../../shared/stores/watchlist_store.dart';
import '../../company/data/company_repository.dart';
import '../../home/data/home_repository.dart';
import '../../search/data/search_repository.dart';
import '../../search/presentation/stock_search_controller.dart';
import '../domain/alert_copy.dart';
import 'create_alert_controller.dart';

/// Opens the create-alert sheet. From the Company bell pass [symbol] (the
/// stock is fixed); from the Alerts tab leave it out and the sheet asks which
/// stock. Shows an "Alert set" snackbar on [context] when one is saved.
Future<PriceAlert?> showCreateAlertSheet(BuildContext context, {String? symbol, String? name}) async {
  HapticFeedback.selectionClick();
  final created = await XBottomSheet.show<PriceAlert>(
    context,
    title: 'Create alert',
    child: _Sheet(symbol: symbol, name: name),
  );
  if (created != null && context.mounted) {
    HapticFeedback.selectionClick();
    XSnack.show(context, 'Alert set: ${alertShort(created)}');
  }
  return created;
}

class _Sheet extends StatelessWidget {
  const _Sheet({this.symbol, this.name});
  final String? symbol, name;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (ctx) => CreateAlertController(
          store: ctx.read<AlertsStore>(),
          companies: ctx.read<CompanyRepository>(),
          picker: StockSearchController(ctx.read<SearchRepository>(), ctx.read<HomeRepository>()),
          symbol: symbol,
          name: name,
        ),
        child: const _Form(),
      );
}

class _Form extends StatefulWidget {
  const _Form();

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final _search = TextEditingController();
  final _price = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CreateAlertController>();
    final noteSeen = context.watch<AlertsStore>().delayNoteSeen;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('STOCK', style: XText.overline.copyWith(color: XColors.textFaint)),
      const SizedBox(height: 8),
      if (c.symbol == null) _Picker(controller: _search) else _Chosen(c: c),
      if (c.symbol != null) ...[
        const SizedBox(height: XSpace.s20),
        Text('ALERT ME WHEN', style: XText.overline.copyWith(color: XColors.textFaint)),
        const SizedBox(height: 4),
        for (final t in AlertType.values) _TypeOption(type: t, selected: c.type == t, onTap: () => c.setType(t)),
        if (c.isPriceType) ...[
          const SizedBox(height: XSpace.s12),
          XTextField(
            controller: _price,
            onChanged: c.setValue,
            prefix: '₹',
            hint: c.type == AlertType.priceAbove ? 'Price it goes above' : 'Price it goes below',
            semanticLabel: 'Alert price',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
            errorText: c.valueError,
          ),
          if (c.currentPrice != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(children: [
                const Text('Now ', style: XText.label),
                MetricText(c.currentPrice!, style: XText.label.copyWith(color: XColors.text)),
                Flexible(
                  child: Text(' · ${c.currentPrice!.source} · Delayed 15 min',
                      style: XText.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ]),
            ),
        ],
      ],
      if (!noteSeen) ...[
        const SizedBox(height: XSpace.s16),
        const _DelayNote(),
      ],
      const SizedBox(height: XSpace.s20),
      if (c.isFull || c.formError != null)
        Padding(
          padding: const EdgeInsets.only(bottom: XSpace.s12),
          child: Text(
            c.formError ??
                'You have ${AlertsStore.maxActive} alerts, the most we allow. Delete one to add another.',
            style: XText.label.copyWith(color: XColors.watch),
          ),
        ),
      XButton(
        label: 'Create alert',
        onPressed: c.canCreate
            ? () {
                final made = c.submit();
                if (made != null) Navigator.of(context).pop(made);
              }
            : null,
      ),
    ]);
  }
}

/// Search field + watchlist shortcuts + results, until a stock is picked.
class _Picker extends StatelessWidget {
  const _Picker({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CreateAlertController>();
    final p = c.picker;
    final starred = context.watch<WatchlistStore>().symbols;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      XSearchBar(controller: controller, onChanged: p.onQueryChanged, hint: 'Search by name or symbol'),
      const SizedBox(height: 8),
      if (p.phase == SearchPhase.idle && starred.isNotEmpty) ...[
        const SizedBox(height: 4),
        const Text('From your watchlist', style: XText.label),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final s in starred.take(8))
            GestureDetector(
              onTap: () => c.chooseSymbol(s),
              behavior: HitTestBehavior.opaque,
              child: Container(
                constraints: const BoxConstraints(minHeight: XSpace.minTouch),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(color: XColors.surface2, borderRadius: BorderRadius.circular(XRadius.chip)),
                child: Text(s, style: XText.label.copyWith(color: XColors.text, fontWeight: FontWeight.w600)),
              ),
            ),
        ]),
      ],
      if (p.phase == SearchPhase.loading) const Padding(padding: EdgeInsets.all(XSpace.s12), child: Text('Searching…', style: XText.label)),
      if (p.phase == SearchPhase.empty)
        Padding(
          padding: const EdgeInsets.all(XSpace.s12),
          child: Text("No company found for '${p.query.trim()}'. Try the NSE symbol.", style: XText.label),
        ),
      if (p.phase == SearchPhase.error)
        const Padding(
          padding: EdgeInsets.all(XSpace.s12),
          child: Text("Couldn't search right now. Try again in a moment.", style: XText.label),
        ),
      if (p.phase == SearchPhase.results)
        for (final r in p.results.take(5))
          InkWell(
            onTap: () => c.choose(r),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    Text(r.symbol, style: XText.bodyL.copyWith(fontWeight: FontWeight.w600)),
                    Text(r.name, style: XText.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ]),
                ),
              ]),
            ),
          ),
    ]);
  }
}

class _Chosen extends StatelessWidget {
  const _Chosen({required this.c});
  final CreateAlertController c;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: XSpace.s16, vertical: 12),
        decoration: BoxDecoration(color: XColors.surface2, borderRadius: XRadius.buttonR),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(c.symbol!, style: XText.bodyL.copyWith(fontWeight: FontWeight.w600)),
              if (c.name.isNotEmpty) Text(c.name, style: XText.label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          ),
          if (!c.fixedStock)
            GestureDetector(
              onTap: c.changeStock,
              behavior: HitTestBehavior.opaque,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: XSpace.minTouch, minWidth: XSpace.minTouch),
                child: Center(child: Text('Change', style: XText.label.copyWith(color: XColors.info))),
              ),
            ),
        ]),
      );
}

class _TypeOption extends StatelessWidget {
  const _TypeOption({required this.type, required this.selected, required this.onTap});
  final AlertType type;
  final bool selected;
  final VoidCallback onTap;

  static const _labels = {
    AlertType.priceAbove: 'Price goes above',
    AlertType.priceBelow: 'Price goes below',
    AlertType.redFlag: 'Any new red flag',
    AlertType.results: 'Quarterly results are out',
  };

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: _labels[type],
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: XSpace.minTouch + 4),
            child: Row(children: [
              Icon(selected ? LucideIcons.circleCheck : LucideIcons.circle,
                  size: 22, color: selected ? XColors.info : XColors.textFaint),
              const SizedBox(width: 12),
              Expanded(
                child: Text(_labels[type]!,
                    style: XText.bodyL.copyWith(color: selected ? XColors.text : XColors.textSecondary)),
              ),
            ]),
          ),
        ),
      );
}

class _DelayNote extends StatelessWidget {
  const _DelayNote();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(XSpace.s12),
        decoration: BoxDecoration(color: XColors.surface2, borderRadius: XRadius.buttonR),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(LucideIcons.clock, size: 18, color: XColors.info),
          const SizedBox(width: 10),
          Expanded(child: Text(delayNote, style: XText.label.copyWith(color: XColors.textSecondary))),
        ]),
      );
}

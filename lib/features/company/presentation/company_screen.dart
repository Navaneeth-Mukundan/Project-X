import '../../../core/realtime/socket_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../shared/models/company.dart';
import '../../../shared/models/status.dart';
import '../../../shared/stores/recent_store.dart';
import '../../../shared/stores/watchlist_store.dart';
import '../../alerts/presentation/create_alert_sheet.dart';
import '../data/company_repository.dart';
import '../domain/company_placeholder.dart';
import 'chart_section.dart';
import 'company_controller.dart';
import '../../../shared/stores/settings_store.dart';
import 'company_sheets.dart';
import 'health_visual.dart';

/// M6. Opens on top of any tab. Five states: loading (skeleton), data,
/// empty (unknown symbol), error (retry), stale (cached + amber bar).
///
/// Owns its controllers: one for the company, one for the chart.
class CompanyScreen extends StatelessWidget {
  const CompanyScreen({super.key, required this.symbol});
  final String symbol;

  @override
  Widget build(BuildContext context) {
    final sym = symbol.toUpperCase();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (ctx) => CompanyController(
            ctx.read<CompanyRepository>(),
            sym,
            socket: ctx.read<SocketService>(),
            onLoaded: (co) => ctx.read<RecentStore>().addViewed(ViewedStock(co.symbol, co.name, co.sector)),
          )..load(),
        ),
        ChangeNotifierProvider(
          create: (ctx) => ChartController(
            ctx.read<CompanyRepository>(),
            sym,
            range: ctx.read<SettingsStore>().preferences.chartRange,
          )..load(),
        ),
      ],
      child: _CompanyView(symbol: sym),
    );
  }
}

class _CompanyView extends StatefulWidget {
  const _CompanyView({required this.symbol});
  final String symbol;

  @override
  State<_CompanyView> createState() => _CompanyViewState();
}

class _CompanyViewState extends State<_CompanyView> {
  String get _sym => widget.symbol;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CompanyController>();
    final fetched = c.data;
    final starred = context.watch<WatchlistStore>().contains(_sym);

    return XScaffold(
      banner: fetched != null && fetched.stale ? StaleBanner(asOf: fetched.fetchedAt) : null,
      body: Column(children: [
        _TopBar(
          exchange: fetched?.data.exchange ?? 'NSE',
          symbol: _sym,
          starred: starred,
          onBack: () => Navigator.of(context).maybePop(),
          onStar: _toggleStar,
          onBell: _openAlert,
          onShare: () => XSnack.show(context, 'Sharing arrives in a later step'),
        ),
        Expanded(child: _body(c)),
      ]),
    );
  }

  Widget _body(CompanyController c) {
    final fetched = c.data;
    if (fetched != null) {
      return RefreshIndicator(
        color: XColors.info,
        backgroundColor: XColors.surface2,
        onRefresh: c.refresh,
        child: _Content(company: fetched.data),
      );
    }
    if (c.error != null) {
      if (c.isNotFound) {
        return EmptyState(message: "No company found for '$_sym'. Try the NSE symbol.");
      }
      return ErrorState.fromError(c.error, onRetry: c.retry);
    }
    // Loading: the real layout on placeholder data, shimmering.
    return IgnorePointer(
      child: XSkeleton(
        loading: true,
        child: _Content(company: companyPlaceholder, skeleton: true),
      ),
    );
  }

  void _toggleStar() {
    HapticFeedback.selectionClick();
    final added = context.read<WatchlistStore>().toggle(_sym);
    XSnack.show(context, added ? 'Added $_sym to your watchlist' : 'Removed $_sym');
  }

  void _openAlert() {
    showCreateAlertSheet(context, symbol: _sym, name: context.read<CompanyController>().data?.data.name);
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.exchange,
    required this.symbol,
    required this.starred,
    required this.onBack,
    required this.onStar,
    required this.onBell,
    required this.onShare,
  });
  final String exchange, symbol;
  final bool starred;
  final VoidCallback onBack, onStar, onBell, onShare;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(XSpace.screenPad, XSpace.s8, XSpace.screenPad, XSpace.s8),
        child: Row(children: [
          XIconButton(icon: LucideIcons.arrowLeft, semanticLabel: 'Back', onPressed: onBack),
          Expanded(
            child: Text('$exchange · $symbol',
                textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: XText.bodyL.copyWith(fontWeight: FontWeight.w600)),
          ),
          XIconButton(icon: LucideIcons.bell, semanticLabel: 'Create alert', onPressed: onBell),
          const SizedBox(width: XSpace.s8),
          XIconButton(
            icon: LucideIcons.star,
            semanticLabel: starred ? 'Remove from watchlist' : 'Add to watchlist',
            color: starred ? XColors.watch : XColors.text,
            background: starred ? XColors.watchBg : XColors.surface,
            onPressed: onStar,
          ),
          const SizedBox(width: XSpace.s8),
          XIconButton(icon: LucideIcons.share2, semanticLabel: 'Share', onPressed: onShare),
        ]),
      );
}

class _Content extends StatelessWidget {
  const _Content({required this.company, this.skeleton = false});
  final Company company;
  final bool skeleton;

  @override
  Widget build(BuildContext context) {
    final c = company;
    final q = c.quote;
    final gap = const SizedBox(height: XSpace.cardGap);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(XSpace.screenPad, XSpace.s8, XSpace.screenPad, XSpace.s32),
      children: [
        // 2. Name, sector, cap size
        Text(c.name, style: XText.h1),
        const SizedBox(height: XSpace.s4),
        Text(_subtitle(c), style: XText.label),
        const SizedBox(height: XSpace.s16),

        // 3. Price + change + source
        MetricText(q.price, style: XText.display),
        const SizedBox(height: XSpace.s6),
        Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 10, children: [
          PriceChange(pct: q.changePct.value, style: XText.bodyL),
          Text(q.change.value == null ? '' : q.change.display, style: XText.label),
        ]),
        const SizedBox(height: XSpace.s6),
        SourceLine(
          source: 'Delayed ${q.delayMinutes} min · ${q.price.source}',
          asOf: q.price.asOf,
        ),
        const SizedBox(height: XSpace.s16),

        // 4. Chart
        if (skeleton)
          const XCard(child: SizedBox(height: XSize.chartCardHeight))
        else
          const ChartSection(),
        gap,

        // 5. Why it moved (hidden on quiet days)
        if (c.whyMoved != null) ...[_WhyMoved(c.whyMoved!), gap],

        // 6. Health at a glance
        const Padding(
          padding: EdgeInsets.only(top: XSpace.s12, bottom: XSpace.s12),
          child: SectionHeader(title: 'Health at a glance'),
        ),
        HealthGrid(children: [
          for (final h in c.health)
            HealthCardTile(
              title: h.title,
              status: h.status,
              metric: h.metric,
              say: h.say,
              visual: HealthVisual.hasVisual(h) ? HealthVisual(card: h) : null,
              onTap: skeleton ? null : () => showHealthSheet(context, h),
            ),
        ]),
        gap,

        // 7. Red flags
        _RedFlagsCard(company: c, skeleton: skeleton),
        gap,

        // 8. What they do
        XCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('What they do', style: XText.h2),
            const SizedBox(height: XSpace.s8),
            Text(c.about.say, style: XText.body),
            if (c.about.revenueSplit.isNotEmpty) ...[
              const SizedBox(height: XSpace.s16),
              SplitBar(slices: [
                for (final s in c.about.revenueSplit) SplitSlice(s.label, s.pct),
              ]),
            ],
          ]),
        ),
        const SizedBox(height: XSpace.s16),

        // 9. Trust note
        _TrustNote(company: c),
      ],
    );
  }

  static String _subtitle(Company c) {
    final cap = c.capSize.isEmpty ? '' : '${c.capSize[0].toUpperCase()}${c.capSize.substring(1)} cap';
    return [c.sector, cap].where((s) => s.isNotEmpty).join(' · ');
  }
}

class _WhyMoved extends StatelessWidget {
  const _WhyMoved(this.w);
  final WhyMoved w;

  @override
  Widget build(BuildContext context) => XCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('WHY IT MOVED TODAY', style: XText.overline),
          const SizedBox(height: XSpace.s8),
          Text(w.say, style: XText.bodyL),
          const SizedBox(height: XSpace.s10),
          SourceLine(source: w.source, asOf: w.asOf),
        ]),
      );
}

class _RedFlagsCard extends StatelessWidget {
  const _RedFlagsCard({required this.company, required this.skeleton});
  final Company company;
  final bool skeleton;

  Status get _worst {
    final s = company.redFlags.items.map((e) => e.status);
    if (s.contains(Status.bad)) return Status.bad;
    if (s.contains(Status.watch)) return Status.watch;
    return s.isEmpty ? Status.neutral : Status.good;
  }

  @override
  Widget build(BuildContext context) {
    final rf = company.redFlags;
    return XCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Expanded(child: Text('Red flags', style: XText.h2)),
          if (rf.summary.isNotEmpty) StatusPill(status: _worst, text: rf.summary),
        ]),
        const SizedBox(height: XSpace.s4),
        for (final f in rf.items)
          InkWell(
            onTap: skeleton ? null : () => showRedFlagSheet(context, f, company),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: XSpace.minTouch + 8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: XSpace.s6),
                child: Row(children: [
                  StatusIcon(status: f.status),
                  const SizedBox(width: XSpace.s12),
                  Expanded(
                    flex: 3,
                    child: Text(f.title, style: XText.body.copyWith(color: XColors.text)),
                  ),
                  const SizedBox(width: XSpace.s8),
                  Expanded(
                    flex: 2,
                    child: Text(f.display,
                        textAlign: TextAlign.end,
                        style: XText.label.copyWith(color: f.status.fg)),
                  ),
                ]),
              ),
            ),
          ),
      ]),
    );
  }
}

class _TrustNote extends StatelessWidget {
  const _TrustNote({required this.company});
  final Company company;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: XSpace.s4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Padding(
            padding: EdgeInsets.only(top: XSpace.s2),
            child: Icon(LucideIcons.shieldCheck, size: XIcon.sm, color: XColors.info),
          ),
          const SizedBox(width: XSpace.s10),
          Expanded(
            child: Text(
              'Numbers come from NSE and company filings, delayed ${company.meta.dataDelay}. '
              'Updated ${formatTimeIst(company.meta.generatedAt)}. '
              'Project X explains companies. It is not investment advice.',
              style: XText.caption,
            ),
          ),
        ]),
      );
}

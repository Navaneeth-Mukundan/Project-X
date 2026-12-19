import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/network/api_error.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../shared/models/home.dart';
import '../../../shared/models/status.dart';
import '../../../shared/stores/recent_store.dart';
import '../data/home_repository.dart';
import '../domain/home_placeholder.dart';
import 'home_controller.dart';

/// M4 (tab 1). Five states: loading (skeleton), data, empty (no watchlist),
/// error (retry), stale (cached + amber bar).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (ctx) => HomeController(ctx.read<HomeRepository>())..load(),
        child: const _HomeView(),
      );
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<HomeController>();
    final fetched = c.data;
    return XScaffold(
      banner: fetched != null && fetched.stale ? StaleBanner(asOf: fetched.fetchedAt) : null,
      body: _body(c),
    );
  }

  Widget _body(HomeController c) {
    final fetched = c.data;
    if (fetched != null) {
      return RefreshIndicator(
        color: XColors.info,
        backgroundColor: XColors.surface2,
        onRefresh: c.refresh,
        child: _HomeContent(data: fetched.data),
      );
    }
    if (c.error != null) {
      final e = c.error;
      return ErrorState(
        message: e is AppException ? e.userMessage : 'Something went wrong. Please try again.',
        onRetry: c.retry,
      );
    }
    return IgnorePointer(
      child: XSkeleton(
        loading: true,
        child: _HomeContent(data: homePlaceholder, skeleton: true),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.data, this.skeleton = false});
  final HomeData data;
  final bool skeleton;

  static const _gap = SizedBox(height: XSpace.s24);

  @override
  Widget build(BuildContext context) {
    final recent = context.watch<RecentStore>().viewed;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(XSpace.screenPad, 12, XSpace.screenPad, XSpace.s32),
      children: [
        _Header(user: data.user),
        const SizedBox(height: XSpace.s16),
        XSearchBar(onTap: skeleton ? null : () => context.push(Routes.search)),
        _gap,
        if (data.indices.isNotEmpty) ...[
          _MarketStrip(indices: data.indices, delay: data.meta.dataDelay, skeleton: skeleton),
          _gap,
        ],
        SectionHeader(
          title: 'Your stocks today',
          actionLabel: data.watchlist.isEmpty ? null : 'See all',
          onAction: () => context.go(Routes.watchlist),
        ),
        const SizedBox(height: 4),
        if (data.watchlist.isEmpty)
          XCard(
            child: Column(children: [
              const Text('Star a stock to see it here', style: XText.body),
              const SizedBox(height: XSpace.s16),
              XButton(
                label: 'Search stocks',
                kind: XButtonKind.secondary,
                onPressed: () => context.push(Routes.search),
              ),
            ]),
          )
        else
          XCard(
            padding: const EdgeInsets.symmetric(horizontal: XSpace.s16, vertical: 4),
            child: Column(children: [
              for (var i = 0; i < data.watchlist.take(5).length; i++) ...[
                if (i > 0) const Divider(height: 1, color: XColors.border),
                _WatchRow(item: data.watchlist[i], enabled: !skeleton),
              ],
            ]),
          ),
        if (data.redFlags.isNotEmpty) ...[
          _gap,
          const SectionHeader(title: 'Red flags in your watchlist'),
          const SizedBox(height: 8),
          XCard(
            padding: const EdgeInsets.symmetric(horizontal: XSpace.s16, vertical: 6),
            child: Column(children: [
              for (final f in data.redFlags) _FlagRow(item: f, enabled: !skeleton),
            ]),
          ),
        ],
        if (recent.isNotEmpty && !skeleton) ...[
          _gap,
          const SectionHeader(title: 'Recently viewed'),
          const SizedBox(height: 8),
          _RecentCards(items: recent),
        ],
        if (data.mostSearched.isNotEmpty) ...[
          _gap,
          const SectionHeader(title: 'Most searched today'),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final s in data.mostSearched.take(10))
              _SymbolChip(
                symbol: s.symbol,
                pct: s.changePct?.value,
                onTap: skeleton ? null : () => context.push(Routes.company(s.symbol)),
              ),
          ]),
        ],
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.user});
  final HomeUser user;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final name = user.firstName.isEmpty ? '' : ', ${user.firstName}';
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${greetingIst(now)}$name', style: XText.h2),
          const SizedBox(height: 2),
          Text(formatDateIst(now), style: XText.label),
        ]),
      ),
      Stack(clipBehavior: Clip.none, children: [
        XIconButton(
          icon: LucideIcons.bell,
          semanticLabel: user.unreadAlerts > 0 ? 'Alerts, ${user.unreadAlerts} unread' : 'Alerts',
          onPressed: () => context.go(Routes.alerts),
        ),
        if (user.unreadAlerts > 0)
          Positioned(
            right: 10,
            top: 10,
            child: Container(
              width: 10, height: 10,
              decoration: BoxDecoration(
                color: XColors.info, shape: BoxShape.circle,
                border: Border.all(color: XColors.bg, width: 2),
              ),
            ),
          ),
      ]),
    ]);
  }
}

class _MarketStrip extends StatelessWidget {
  const _MarketStrip({required this.indices, required this.delay, required this.skeleton});
  final List<IndexQuote> indices;
  final String delay;
  final bool skeleton;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // Swipeable; cards size themselves, so large text never clips.
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var i = 0; i < indices.length; i++) ...[
              if (i > 0) const SizedBox(width: XSpace.cardGap),
              SizedBox(
                width: 156,
                child: XCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(indices[i].name, style: XText.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      MetricText(indices[i].price, style: XText.number.copyWith(fontSize: 20)),
                      const SizedBox(height: 2),
                      PriceChange(pct: indices[i].changePct.value),
                    ],
                  ),
                ),
              ),
            ],
          ]),
        ),
      ),
      const SizedBox(height: 8),
      Text('Delayed $delay · NSE', style: XText.caption),
    ]);
  }
}

class _WatchRow extends StatelessWidget {
  const _WatchRow({required this.item, required this.enabled});
  final WatchItem item;
  final bool enabled;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: enabled ? () => context.push(Routes.company(item.symbol)) : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(children: [
              Expanded(
                flex: 3,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    Text(item.symbol, style: XText.bodyL.copyWith(fontWeight: FontWeight.w600)),
                    if (item.flags > 0)
                      StatusPill(status: item.flags > 1 ? Status.bad : Status.watch,
                          text: '${item.flags} ${item.flags == 1 ? 'flag' : 'flags'}'),
                  ]),
                  const SizedBox(height: 2),
                  // Line 2 is always the company name.
                  Text(item.name, style: XText.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                  // Line 3 only when there is something to say about today.
                  if (item.whyMovedSay != null && item.whyMovedSay!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(item.whyMovedSay!,
                          style: XText.label.copyWith(color: XColors.info),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                ]),
              ),
              const SizedBox(width: 12),
              // Not flexible: hugs its content, flush right. Capped so large
              // text shrinks the price instead of squeezing the left side.
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.42),
                child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: MetricText(item.price, style: XText.bodyL.copyWith(fontFamily: 'SpaceGrotesk')),
                  ),
                  PriceChange(pct: item.changePct.value),
                ]),
              ),
            ]),
          ),
        ),
      );
}

class _FlagRow extends StatelessWidget {
  const _FlagRow({required this.item, required this.enabled});
  final FlaggedStock item;
  final bool enabled;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: enabled ? () => context.push(Routes.company(item.symbol)) : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: XSpace.minTouch + 12),
          child: Row(children: [
            StatusIcon(status: item.flag.status),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.flag.title, style: XText.body.copyWith(color: XColors.text)),
                Text(item.symbol, style: XText.caption),
              ]),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: Text(item.flag.display,
                  textAlign: TextAlign.end,
                  style: XText.label.copyWith(color: item.flag.status.fg)),
            ),
          ]),
        ),
      );
}

class _RecentCards extends StatelessWidget {
  const _RecentCards({required this.items});
  final List<ViewedStock> items;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: XSpace.cardGap),
            SizedBox(
              width: 164,
              child: XCard(
                onTap: () => context.push(Routes.company(items[i].symbol)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(items[i].symbol, style: XText.bodyL.copyWith(fontWeight: FontWeight.w600)),
                    Text(items[i].name, style: XText.body, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(items[i].sector, style: XText.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ),
          ],
        ]),
      ),
    );
  }
}

/// Compact chip: symbol + small % change. Wraps; hugs its content (never
/// stretches to full width) but keeps a 44 px touch height.
class _SymbolChip extends StatelessWidget {
  const _SymbolChip({required this.symbol, required this.pct, required this.onTap});
  final String symbol;
  final double? pct;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: symbol,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: XColors.surface2,
              borderRadius: BorderRadius.circular(XRadius.chip),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: XSpace.minTouch),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(symbol, style: XText.label.copyWith(color: XColors.text, fontWeight: FontWeight.w600)),
                  if (pct != null) ...[
                    const SizedBox(width: 8),
                    PriceChange(pct: pct, style: XText.caption),
                  ],
                ]),
              ),
            ),
          ),
        ),
      );
}

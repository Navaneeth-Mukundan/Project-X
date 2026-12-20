import '../../../core/realtime/socket_service.dart';
import 'package:flutter/material.dart';
import '../../../core/auth/session_service.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/widgets.dart';
import '../../../shared/models/home.dart';
import '../../../shared/stores/alerts_store.dart';
import '../../../shared/stores/recent_store.dart';
import '../../../shared/stores/watchlist_store.dart';
import '../../watchlist/data/watchlist_repository.dart';
import '../../watchlist/presentation/watchlist_feed.dart';
import '../data/home_repository.dart';
import '../domain/home_placeholder.dart';
import 'home_controller.dart';

/// M4 (tab 1). Five states: loading (skeleton), data, empty (no watchlist),
/// error (retry), stale (cached + amber bar).
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (ctx) => HomeController(
          ctx.read<HomeRepository>(),
          WatchlistFeed(ctx.read<WatchlistRepository>(), ctx.read<WatchlistStore>(), socket: ctx.read<SocketService>()),
        )..load(),
        child: const _HomeView(),
      );
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<HomeController>();
    final fetched = c.data;
    // One amber bar for either source; it shows the older of the two times.
    final times = [
      if (fetched != null && fetched.stale) fetched.fetchedAt,
      ?c.feed.staleSince,
    ]..sort();
    return XScaffold(
      banner: times.isNotEmpty ? StaleBanner(asOf: times.first) : null,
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
        child: _HomeContent(data: fetched.data, feed: c.feed),
      );
    }
    if (c.error != null) {
      return ErrorState.fromError(c.error, onRetry: c.retry);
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
  const _HomeContent({required this.data, this.feed, this.skeleton = false});
  final HomeData data;

  /// The local watchlist's numbers. Null while the whole page is a skeleton.
  final WatchlistFeed? feed;
  final bool skeleton;

  static const _gap = SizedBox(height: XSpace.s24);

  @override
  Widget build(BuildContext context) {
    final recent = context.watch<RecentStore>().viewed;
    final unread = skeleton ? 0 : context.watch<AlertsStore>().unread;
    final starred = skeleton ? 0 : context.watch<WatchlistStore>().length;
    final f = feed;
    // Skeleton rows while the starred stocks' numbers are on their way.
    final watchLoading = skeleton || (f != null && f.loading);
    final watch = watchLoading
        ? homePlaceholder.watchlist.take(skeleton ? 3 : starred.clamp(1, 5)).toList()
        : f!.biggestMoves();
    final flagged = watchLoading ? const <FlaggedStock>[] : f!.flagged;
    final watchEmpty = !skeleton && starred == 0;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(XSpace.screenPad, XSpace.s12, XSpace.screenPad, XSpace.s32),
      children: [
        _Header(user: data.user, unread: unread),
        const SizedBox(height: XSpace.s16),
        XSearchBar(onTap: skeleton ? null : () => context.push(Routes.search)),
        _gap,
        if (data.indices.isNotEmpty) ...[
          _MarketStrip(indices: data.indices, delay: data.meta.dataDelay, skeleton: skeleton),
          _gap,
        ],
        SectionHeader(
          title: 'Your stocks today',
          actionLabel: watchEmpty ? null : 'See all',
          onAction: () => context.go(Routes.watchlist),
        ),
        const SizedBox(height: XSpace.s4),
        if (watchEmpty)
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
        else if (!watchLoading && watch.isEmpty)
          const XCard(
            child: Text("Couldn't load your stocks right now. Pull down to try again.", style: XText.body),
          )
        else
          XSkeleton(
            loading: watchLoading && !skeleton,
            child: XCard(
              padding: const EdgeInsets.symmetric(horizontal: XSpace.s16, vertical: XSpace.s4),
              child: Column(children: [
                for (var i = 0; i < watch.length; i++) ...[
                  if (i > 0) const Divider(height: 1, color: XColors.border),
                  StockRow(
                    symbol: watch[i].symbol,
                    name: watch[i].name,
                    price: watch[i].price,
                    changePct: watch[i].changePct.value,
                    flags: watch[i].flags,
                    whyMovedSay: watch[i].whyMovedSay,
                    onTap: watchLoading ? null : () => context.push(Routes.company(watch[i].symbol)),
                  ),
                ],
              ]),
            ),
          ),
        if (flagged.isNotEmpty) ...[
          _gap,
          const SectionHeader(title: 'Red flags in your watchlist'),
          const SizedBox(height: XSpace.s8),
          XCard(
            padding: const EdgeInsets.symmetric(horizontal: XSpace.s16, vertical: XSpace.s6),
            child: Column(children: [
              for (final fl in flagged) _FlagRow(item: fl, enabled: !skeleton),
            ]),
          ),
        ],
        if (recent.isNotEmpty && !skeleton) ...[
          _gap,
          const SectionHeader(title: 'Recently viewed'),
          const SizedBox(height: XSpace.s8),
          _RecentCards(items: recent),
        ],
        if (data.mostSearched.isNotEmpty) ...[
          _gap,
          const SectionHeader(title: 'Most searched today'),
          const SizedBox(height: XSpace.s12),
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
  const _Header({required this.user, required this.unread});
  final HomeUser user;

  /// Alerts that fired since History was last opened (local, from AlertsStore).
  final int unread;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    // The signed-in person's name wins over the sample name in mock /home.
    final first = context.watch<SessionService>().firstName;
    final shown = first.isEmpty ? user.firstName : first;
    final name = shown.isEmpty ? '' : ', $shown';
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${greetingIst(now)}$name', style: XText.h2),
          const SizedBox(height: XSpace.s2),
          Text(formatDateIst(now), style: XText.label),
        ]),
      ),
      Stack(clipBehavior: Clip.none, children: [
        XIconButton(
          icon: LucideIcons.bell,
          semanticLabel: unread > 0 ? 'Alerts, $unread unread' : 'Alerts',
          onPressed: () => context.go(Routes.alerts),
        ),
        if (unread > 0)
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
                width: XSize.watchCardWidth,
                child: XCard(
                  padding: const EdgeInsets.symmetric(horizontal: XSpace.s14, vertical: XSpace.s12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(indices[i].name, style: XText.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: XSpace.s2),
                      MetricText(indices[i].price, style: XText.numberS),
                      const SizedBox(height: XSpace.s2),
                      PriceChange(pct: indices[i].changePct.value),
                    ],
                  ),
                ),
              ),
            ],
          ]),
        ),
      ),
      const SizedBox(height: XSpace.s8),
      Text('Delayed $delay · NSE', style: XText.caption),
    ]);
  }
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
            const SizedBox(width: XSpace.s12),
            Expanded(
              flex: 3,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.flag.title, style: XText.body.copyWith(color: XColors.text)),
                Text(item.symbol, style: XText.caption),
              ]),
            ),
            const SizedBox(width: XSpace.s8),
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
              width: XSize.flagCardWidth,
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

/// Most-searched chip: symbol + small % change.
class _SymbolChip extends StatelessWidget {
  const _SymbolChip({required this.symbol, required this.pct, required this.onTap});
  final String symbol;
  final double? pct;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => XChip(
        semanticLabel: symbol,
        onTap: onTap,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(symbol, style: XText.label.copyWith(color: XColors.text, fontWeight: FontWeight.w600)),
          if (pct != null) ...[
            const SizedBox(width: XSpace.s8),
            PriceChange(pct: pct, style: XText.caption),
          ],
        ]),
      );
}

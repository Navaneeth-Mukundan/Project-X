import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/widgets.dart';
import '../../../shared/stores/watchlist_store.dart';
import '../../home/domain/home_placeholder.dart';
import '../data/watchlist_repository.dart';
import 'watchlist_controller.dart';
import 'watchlist_feed.dart';

/// M7 (tab 2). Five states: loading (skeleton rows), data, empty (nothing
/// starred), error (retry), stale (cached numbers + amber bar).
class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (ctx) {
          final store = ctx.read<WatchlistStore>();
          return WatchlistController(WatchlistFeed(ctx.read<WatchlistRepository>(), store), store)..start();
        },
        child: const _WatchlistView(),
      );
}

class _WatchlistView extends StatelessWidget {
  const _WatchlistView();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<WatchlistController>();
    final stale = c.feed.staleSince;
    return XScaffold(
      banner: stale != null ? StaleBanner(asOf: stale) : null,
      body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(XSpace.screenPad, 12, XSpace.screenPad, 0),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Watchlist', style: XText.h1),
                if (c.symbols.isNotEmpty)
                  Text('${c.symbols.length} ${c.symbols.length == 1 ? 'stock' : 'stocks'}', style: XText.label),
              ]),
            ),
            XIconButton(
              icon: LucideIcons.search,
              semanticLabel: 'Search stocks',
              onPressed: () => context.push(Routes.search),
            ),
          ]),
        ),
        Expanded(child: _body(context, c)),
      ]),
    );
  }

  Widget _body(BuildContext context, WatchlistController c) {
    if (c.symbols.isEmpty) {
      return EmptyState(
        message: 'Star a stock to see it here',
        actionLabel: 'Search stocks',
        onAction: () => context.push(Routes.search),
      );
    }
    if (c.feed.allFailed) {
      return ErrorState(
        message: "Couldn't load your stocks. Check your connection and try again.",
        onRetry: c.feed.refresh,
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(XSpace.screenPad, XSpace.s16, XSpace.screenPad, 4),
        child: XSegmented<WatchSort>(
          options: const {
            WatchSort.mine: 'My order',
            WatchSort.move: 'Biggest move',
            WatchSort.name: 'A–Z',
          },
          selected: c.sort,
          onChanged: c.setSort,
        ),
      ),
      Expanded(
        child: RefreshIndicator(
          color: XColors.info,
          backgroundColor: XColors.surface2,
          onRefresh: c.feed.refresh,
          child: _List(c: c),
        ),
      ),
    ]);
  }
}

class _List extends StatelessWidget {
  const _List({required this.c});
  final WatchlistController c;

  @override
  Widget build(BuildContext context) {
    final symbols = c.symbols;
    return ReorderableListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(XSpace.screenPad, 8, XSpace.screenPad, XSpace.s32),
      buildDefaultDragHandles: false,
      itemCount: symbols.length,
      onReorder: c.reorder,
      // Keep the dragged row looking like a row, not a Material elevation slab.
      proxyDecorator: (child, _, _) => Material(color: Colors.transparent, child: child),
      itemBuilder: (context, i) {
        final s = symbols[i];
        return Padding(
          key: ValueKey(s),
          padding: const EdgeInsets.only(bottom: 8),
          child: _Swipe(
            symbol: s,
            child: _Row(symbol: s, index: i, c: c),
          ),
        );
      },
    );
  }
}

/// Swipe left to remove, with an Undo snackbar.
class _Swipe extends StatelessWidget {
  const _Swipe({required this.symbol, required this.child});
  final String symbol;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: XRadius.cardR,
        child: Dismissible(
          key: ValueKey('dismiss-$symbol'),
          direction: DismissDirection.endToStart,
          background: Container(
            color: XColors.badBg,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: XSpace.s20),
            child: const Icon(LucideIcons.trash2, color: XColors.bad, semanticLabel: 'Remove'),
          ),
          onDismissed: (_) {
            final c = context.read<WatchlistController>();
            final at = c.remove(symbol);
            HapticFeedback.selectionClick();
            XSnack.show(
              context,
              'Removed $symbol',
              onUndo: at == null ? null : () => c.undoRemove(symbol, at),
            );
          },
          child: child,
        ),
      );
}

class _Row extends StatelessWidget {
  const _Row({required this.symbol, required this.index, required this.c});
  final String symbol;
  final int index;
  final WatchlistController c;

  @override
  Widget build(BuildContext context) {
    final q = c.feed.quotes[symbol];
    final failed = c.feed.failed.contains(symbol);
    final handle = c.canReorder
        ? ReorderableDragStartListener(
            index: index,
            child: const SizedBox(
              width: XSpace.minTouch,
              height: XSpace.minTouch,
              child: Icon(LucideIcons.gripVertical, size: 20, color: XColors.textFaint, semanticLabel: 'Drag to reorder'),
            ),
          )
        : null;

    final Widget row;
    if (q != null) {
      row = StockRow(
        symbol: q.item.symbol,
        name: q.item.name,
        price: q.item.price,
        changePct: q.item.changePct.value,
        flags: q.item.flags,
        trailing: handle,
        onTap: () => context.push(Routes.company(symbol)),
      );
    } else if (failed) {
      row = StockRow(
        symbol: symbol,
        name: "Couldn't load. Pull down to retry.",
        price: null,
        changePct: null,
        trailing: handle,
        onTap: () => context.push(Routes.company(symbol)),
      );
    } else {
      final ph = homePlaceholder.watchlist.first;
      row = IgnorePointer(
        child: XSkeleton(
          loading: true,
          child: StockRow(symbol: symbol, name: ph.name, price: ph.price, changePct: ph.changePct.value),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.only(left: XSpace.s16, right: XSpace.s4),
      decoration: BoxDecoration(color: XColors.surface, borderRadius: XRadius.cardR),
      child: handle == null
          ? Padding(padding: const EdgeInsets.only(right: XSpace.s12), child: row)
          : row,
    );
  }
}

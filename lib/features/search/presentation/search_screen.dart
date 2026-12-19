import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/network/api_error.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/widgets.dart';
import '../../../shared/models/search.dart';
import '../../../shared/stores/recent_store.dart';
import '../../../shared/stores/watchlist_store.dart';
import '../../home/data/home_repository.dart';
import '../data/search_repository.dart';
import 'stock_search_controller.dart';

/// M5. Full screen, opened from Home with `push`. Opening a company is also a
/// `push`, so this screen (and the text in its field) stays alive underneath
/// and is exactly as you left it when you come back.
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (ctx) => StockSearchController(
          ctx.read<SearchRepository>(),
          ctx.read<HomeRepository>(),
        )..loadMostSearched(),
        child: const _SearchView(),
      );
}

class _SearchView extends StatefulWidget {
  const _SearchView();
  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final _field = TextEditingController();

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _open(String symbol) {
    final c = context.read<StockSearchController>();
    context.read<RecentStore>().addSearch(c.query);
    context.push(Routes.company(symbol));
  }

  void _useQuery(String q) {
    _field.value = TextEditingValue(text: q, selection: TextSelection.collapsed(offset: q.length));
    context.read<StockSearchController>().onQueryChanged(q);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<StockSearchController>();
    return XScaffold(
      banner: c.phase == SearchPhase.results && c.stale && c.fetchedAt != null
          ? StaleBanner(asOf: c.fetchedAt!)
          : null,
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(XSpace.screenPad, 8, XSpace.screenPad, 8),
          child: Row(children: [
            XIconButton(
              icon: LucideIcons.arrowLeft,
              semanticLabel: 'Back',
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: XSearchBar(
                controller: _field,
                autofocus: true,
                hint: 'Search by name or symbol',
                onChanged: c.onQueryChanged,
              ),
            ),
          ]),
        ),
        Expanded(child: _body(c)),
      ]),
    );
  }

  Widget _body(StockSearchController c) {
    switch (c.phase) {
      case SearchPhase.idle:
        return _Idle(onPickQuery: _useQuery, onOpen: _open);
      case SearchPhase.loading:
        if (c.results.isNotEmpty) return _Results(results: c.results, onOpen: _open);
        return IgnorePointer(
          child: XSkeleton(
            loading: true,
            child: _Results(
              results: List.generate(
                5,
                (i) => const SearchResult(symbol: 'XXXX', name: 'Company name here', sector: 'Sector'),
              ),
              onOpen: (_) {},
            ),
          ),
        );
      case SearchPhase.results:
        return _Results(results: c.results, onOpen: _open);
      case SearchPhase.empty:
        return EmptyState(message: "No company found for '${c.query.trim()}'. Try the NSE symbol.");
      case SearchPhase.error:
        final e = c.error;
        return ErrorState(
          message: e is AppException ? e.userMessage : 'Something went wrong. Please try again.',
          onRetry: c.retry,
        );
    }
  }
}

class _Idle extends StatelessWidget {
  const _Idle({required this.onPickQuery, required this.onOpen});
  final ValueChanged<String> onPickQuery;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final recent = context.watch<RecentStore>();
    final most = context.select<StockSearchController, List<SearchResult>>((c) => c.mostSearched);
    if (recent.searches.isEmpty && most.isEmpty) {
      return const EmptyState(message: 'Type a company name or NSE symbol, like INFY.');
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(XSpace.screenPad, 4, XSpace.screenPad, XSpace.s32),
      children: [
        if (recent.searches.isNotEmpty) ...[
          SectionHeader(title: 'Recent searches', actionLabel: 'Clear all', onAction: recent.clearSearches),
          for (final q in recent.searches)
            _TapRow(
              onTap: () => onPickQuery(q),
              child: Row(children: [
                const Icon(LucideIcons.history, size: 18, color: XColors.textMuted),
                const SizedBox(width: 12),
                Expanded(child: Text(q, style: XText.body.copyWith(color: XColors.text))),
              ]),
            ),
          const SizedBox(height: XSpace.s16),
        ],
        if (most.isNotEmpty) ...[
          const SectionHeader(title: 'Most searched today'),
          for (var i = 0; i < most.length; i++)
            _TapRow(
              onTap: () => onOpen(most[i].symbol),
              child: Row(children: [
                SizedBox(
                  width: 28,
                  child: Text('${i + 1}', style: XText.label),
                ),
                Expanded(
                  child: Text.rich(TextSpan(children: [
                    TextSpan(
                        text: most[i].symbol,
                        style: XText.body.copyWith(color: XColors.text, fontWeight: FontWeight.w600)),
                    TextSpan(text: '  ${most[i].name}', style: XText.body),
                  ])),
                ),
              ]),
            ),
        ],
      ],
    );
  }
}

class _TapRow extends StatelessWidget {
  const _TapRow({required this.child, required this.onTap});
  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: XSpace.minTouch + 4),
          child: Align(alignment: Alignment.centerLeft, child: child),
        ),
      );
}

class _Results extends StatelessWidget {
  const _Results({required this.results, required this.onOpen});
  final List<SearchResult> results;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final watch = context.watch<WatchlistStore>();
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(XSpace.screenPad, 4, XSpace.screenPad, XSpace.s32),
      itemCount: results.length,
      separatorBuilder: (_, _) => const Divider(height: 1, color: XColors.border),
      itemBuilder: (_, i) {
        final r = results[i];
        final starred = watch.contains(r.symbol);
        return InkWell(
          onTap: () => onOpen(r.symbol),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(r.symbol, style: XText.bodyL.copyWith(fontWeight: FontWeight.w600)),
                  Text(r.name, style: XText.body),
                  const SizedBox(height: 2),
                  Text([r.exchange, if (r.sector.isNotEmpty) r.sector].join(' · '), style: XText.caption),
                ]),
              ),
              XIconButton(
                icon: LucideIcons.star,
                semanticLabel: starred ? 'Remove ${r.symbol} from watchlist' : 'Add ${r.symbol} to watchlist',
                color: starred ? XColors.watch : XColors.textMuted,
                background: starred ? XColors.watchBg : XColors.surface,
                onPressed: () {
                  HapticFeedback.selectionClick();
                  context.read<WatchlistStore>().toggle(r.symbol);
                },
              ),
            ]),
          ),
        );
      },
    );
  }
}

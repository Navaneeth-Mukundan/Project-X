import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/router/nav.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/widgets.dart';
import '../../../shared/models/glossary.dart';
import '../data/glossary_store.dart';
import 'glossary_sheet.dart';

/// M11 from Profile → Help: every term, searchable. Tap one for its sheet.
class GlossaryScreen extends StatefulWidget {
  const GlossaryScreen({super.key});
  @override
  State<GlossaryScreen> createState() => _GlossaryScreenState();
}

class _GlossaryScreenState extends State<GlossaryScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    context.read<GlossaryStore>().load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<GlossaryStore>();
    final hits = store.terms.search(_query);
    return XScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(XSpace.screenPad, XSpace.s8, XSpace.screenPad, XSpace.s32),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              tooltip: 'Back',
              onPressed: () => context.backOr(Routes.profileHelp),
              icon: const Icon(LucideIcons.arrowLeft, size: XIcon.md, color: XColors.text),
            ),
          ),
          const Text('Glossary', style: XText.h1),
          const SizedBox(height: XSpace.s4),
          Text('${store.terms.isEmpty ? 'Plain-words' : store.terms.length} meanings for the words you will see.',
              style: XText.label),
          const SizedBox(height: XSpace.s16),
          XSearchBar(
            hint: 'Search terms, e.g. PE ratio',
            controller: _search,
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: XSpace.s16),
          if (store.loading && store.terms.isEmpty)
            XSkeleton(
              loading: true,
              child: Column(children: [
                for (var i = 0; i < 6; i++)
                  const Padding(
                    padding: EdgeInsets.only(bottom: XSpace.s12),
                    child: XCard(child: Text('Loading a term and its meaning in one line')),
                  ),
              ]),
            )
          else if (store.terms.isEmpty)
            SizedBox(
              height: XSize.panelHeight,
              child: ErrorState.fromError(store.error, onRetry: () => store.load(force: true)),
            )
          else if (hits.isEmpty)
            SizedBox(
              height: XSize.panelHeight,
              child: EmptyState(message: 'No term matches "${_query.trim()}". Try a shorter word.', icon: LucideIcons.search),
            )
          else
            for (final t in hits)
              Padding(
                padding: const EdgeInsets.only(bottom: XSpace.cardGap),
                child: XCard(
                  onTap: () => showGlossaryTermSheet(context, t),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t.term, style: XText.bodyL),
                    const SizedBox(height: XSpace.s4),
                    Text(t.meaning, style: XText.label, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ]),
                ),
              ),
        ],
      ),
    );
  }
}

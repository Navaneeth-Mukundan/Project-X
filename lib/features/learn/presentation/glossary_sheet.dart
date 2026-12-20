import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/widgets.dart';
import '../../../shared/models/glossary.dart';
import '../data/glossary_store.dart';

/// M11: the bottom sheet every ⓘ opens. Shows the saved glossary at once and
/// loads it if it is not there yet. [name] can be a term, its key or an alias.
Future<void> showGlossarySheet(BuildContext context, String name) {
  final store = _storeOf(context);
  store?.load();
  return XBottomSheet.show(context, child: GlossarySheetBody(name: name, store: store));
}

GlossaryStore? _storeOf(BuildContext context) {
  try {
    return context.read<GlossaryStore>();
  } on ProviderNotFoundException {
    return null; // no glossary wired up (a bare widget test)
  }
}

/// Opens one known term without a lookup (from the Glossary list).
Future<void> showGlossaryTermSheet(BuildContext context, GlossaryTerm term) =>
    XBottomSheet.show(context, child: GlossaryTermView(term: term));

class GlossarySheetBody extends StatelessWidget {
  const GlossarySheetBody({super.key, required this.name, required this.store});
  final String name;
  final GlossaryStore? store;

  @override
  Widget build(BuildContext context) {
    final s = store;
    if (s == null) return _Missing(name: name, loading: false, error: null, onRetry: null);
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final term = s.find(name);
        if (term != null) return GlossaryTermView(term: term);
        return _Missing(name: name, loading: s.loading, error: s.error, onRetry: () => s.load(force: true));
      },
    );
  }
}

class _Missing extends StatelessWidget {
  const _Missing({required this.name, required this.loading, required this.error, required this.onRetry});
  final String name;
  final bool loading;
  final Object? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name, style: XText.h2),
        const SizedBox(height: XSpace.s12),
        if (loading)
          const XSkeleton(loading: true, child: Text('A short explanation is on its way to this card.', style: XText.body))
        else ...[
          Text(
            error != null
                ? 'We could not load the explanation. Check your connection and try again.'
                : 'We do not have an explanation for this one yet.',
            style: XText.body,
          ),
          if (error != null && onRetry != null) ...[
            const SizedBox(height: XSpace.s12),
            XButton(label: 'Try again', kind: XButtonKind.secondary, expand: false, onPressed: onRetry),
          ],
        ],
      ]);
}

/// One term: the meaning, a worked example, where it shows up.
class GlossaryTermView extends StatelessWidget {
  const GlossaryTermView({super.key, required this.term});
  final GlossaryTerm term;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(term.term, style: XText.h2),
        const SizedBox(height: XSpace.s8),
        Text(term.meaning, style: XText.bodyL),
        _Block('Example', term.example),
        if (term.seenIn.isNotEmpty) _Block('Where you see it in the app', term.seenIn),
      ]);
}

class _Block extends StatelessWidget {
  const _Block(this.title, this.text);
  final String title, text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: XSpace.s20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title.toUpperCase(), style: XText.overline.copyWith(color: XColors.textFaint)),
          const SizedBox(height: XSpace.s6),
          Text(text, style: XText.body),
        ]),
      );
}

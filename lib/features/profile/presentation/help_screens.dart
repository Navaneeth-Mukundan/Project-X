import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/router/nav.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/utils/app_version.dart';
import '../../../core/widgets/widgets.dart';
import '../data/feedback_repository.dart';
import '../domain/feedback_kinds.dart';
import '../domain/profile_copy.dart';
import 'feedback_controllers.dart';

/// Profile → Help: FAQ, the glossary, and two ways to reach us.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) => XPageScaffold(
        title: 'Help',
        onBack: () => context.backOr(Routes.profile),
        children: [
          SettingsSection(children: [
            SettingsRow(
              icon: LucideIcons.bookOpen,
              title: 'Glossary',
              subtitle: 'Search 30 terms in plain words',
              onTap: () => context.push(Routes.profileGlossary),
            ),
            SettingsRow(
              icon: LucideIcons.messageSquare,
              title: 'Contact support',
              subtitle: 'We reply within 48 hours',
              onTap: () => context.push(Routes.profileContact),
            ),
            SettingsRow(
              icon: LucideIcons.flag,
              title: 'Report wrong data',
              subtitle: 'A number that looks off',
              onTap: () => context.push(Routes.profileReport),
            ),
          ]),
          const SizedBox(height: XSpace.s24),
          const Text('Common questions', style: XText.h2),
          const SizedBox(height: XSpace.s12),
          for (final q in faqItems)
            Padding(
              padding: const EdgeInsets.only(bottom: XSpace.cardGap),
              child: XExpandable(title: q.question, body: q.answer),
            ),
        ],
      );
}

/// Profile → Help → Contact support.
class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (ctx) => ContactController(ctx.read<FeedbackRepository>(), ctx.read<AuthService>(), installedVersionLabel),
        child: const _ContactView(),
      );
}

class _ContactView extends StatefulWidget {
  const _ContactView();
  @override
  State<_ContactView> createState() => _ContactViewState();
}

class _ContactViewState extends State<_ContactView> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ContactController>();
    if (c.sent) {
      return XPageScaffold(
        title: 'Message sent',
        line: 'Thank you. We will reply to ${c.replyTo} within 48 hours.',
        onBack: () => context.backOr(Routes.profileHelp),
        children: [XButton(label: 'Done', onPressed: () => context.backOr(Routes.profileHelp))],
      );
    }
    return XPageScaffold(
      title: 'Contact support',
      line: 'Tell us what happened. We reply within 48 hours, to ${c.replyTo}.',
      onBack: () => context.backOr(Routes.profileHelp),
      children: [
        XTextField(
          controller: _text,
          onChanged: c.setMessage,
          hint: 'Your message',
          semanticLabel: 'Your message',
          minLines: 5,
          maxLines: 8,
          maxLength: 2000,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          errorText: c.messageError,
          enabled: !c.busy,
        ),
        const SizedBox(height: XSpace.s16),
        if (c.error != null) FormError(c.error!),
        XButton(label: 'Send', loading: c.busy, onPressed: c.busy ? null : c.submit),
      ],
    );
  }
}

/// Profile → Help → Report wrong data. [symbol] and [metric] can arrive
/// pre-filled from a link such as `/profile/help/report?symbol=INFY`.
class ReportDataScreen extends StatelessWidget {
  const ReportDataScreen({super.key, this.symbol = '', this.metric = ''});
  final String symbol, metric;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (ctx) =>
            ReportDataController(ctx.read<FeedbackRepository>(), installedVersionLabel, symbol: symbol, metric: metric),
        child: _ReportView(symbol: symbol, metric: metric),
      );
}

class _ReportView extends StatefulWidget {
  const _ReportView({required this.symbol, required this.metric});
  final String symbol, metric;
  @override
  State<_ReportView> createState() => _ReportViewState();
}

class _ReportViewState extends State<_ReportView> {
  late final _symbol = TextEditingController(text: widget.symbol.toUpperCase());
  late final _metric = TextEditingController(text: widget.metric);
  final _note = TextEditingController();

  @override
  void dispose() {
    _symbol.dispose();
    _metric.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ReportDataController>();
    if (c.sent) {
      return XPageScaffold(
        title: 'Thank you',
        line: 'We will check ${c.symbol}: ${c.metric.trim()}. Fixing data is how we earn your trust.',
        onBack: () => context.backOr(Routes.profileHelp),
        children: [XButton(label: 'Done', onPressed: () => context.backOr(Routes.profileHelp))],
      );
    }
    return XPageScaffold(
      title: 'Report wrong data',
      line: 'Tell us which number looks off and where you saw it.',
      onBack: () => context.backOr(Routes.profileHelp),
      children: [
        Text('Stock symbol', style: XText.label.copyWith(color: XColors.textMuted)),
        const SizedBox(height: XSpace.s8),
        XTextField(
          controller: _symbol,
          onChanged: c.setSymbol,
          hint: 'For example INFY',
          semanticLabel: 'Stock symbol',
          textCapitalization: TextCapitalization.characters,
          errorText: c.symbolError,
          enabled: !c.busy,
        ),
        const SizedBox(height: XSpace.s16),
        Text('Where did you see it?', style: XText.label.copyWith(color: XColors.textMuted)),
        const SizedBox(height: XSpace.s8),
        Wrap(spacing: XSpace.s8, runSpacing: XSpace.s8, children: [
          for (final s in ReportScreen.values)
            XChip(
              selected: c.screen == s,
              onTap: () => c.pickScreen(s),
              child: Text(s.label, style: XText.label.copyWith(color: XColors.text, fontWeight: FontWeight.w600)),
            ),
        ]),
        const SizedBox(height: XSpace.s16),
        Text('Which number?', style: XText.label.copyWith(color: XColors.textMuted)),
        const SizedBox(height: XSpace.s8),
        XTextField(
          controller: _metric,
          onChanged: c.setMetric,
          hint: 'For example PE ratio',
          semanticLabel: 'Which number',
          errorText: c.metricError,
          enabled: !c.busy,
        ),
        const SizedBox(height: XSpace.s16),
        Text('Anything else? (optional)', style: XText.label.copyWith(color: XColors.textMuted)),
        const SizedBox(height: XSpace.s8),
        XTextField(
          controller: _note,
          onChanged: c.setNote,
          hint: 'What you expected to see',
          semanticLabel: 'Note',
          minLines: 3,
          maxLines: 5,
          maxLength: 1000,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          enabled: !c.busy,
        ),
        const SizedBox(height: XSpace.s16),
        if (c.error != null) FormError(c.error!),
        XButton(label: 'Send report', loading: c.busy, onPressed: c.busy ? null : c.submit),
      ],
    );
  }
}

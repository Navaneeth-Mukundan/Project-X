import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/router/routes.dart';
import '../../../core/storage/onboarding_flag.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/widgets.dart';

class _Card {
  const _Card(this.icon, this.line);
  final IconData icon;
  final String line;
}

const _cards = [
  _Card(LucideIcons.search, 'Any Indian stock, understood in 30 seconds'),
  _Card(LucideIcons.badgeCheck, 'Real numbers. Source and time on every one.'),
  _Card(LucideIcons.flag, "Red flags you'd never find yourself"),
];

const disclaimer =
    "Project X explains companies. It doesn't tell you what to buy or sell. Not investment advice.";

class OnboardingController extends ChangeNotifier {
  OnboardingController(this.pages);
  final PageController pages;
  int index = 0;

  /// The disclaimer is the last page and has no Skip.
  int get last => _cards.length;
  bool get onDisclaimer => index == last;

  void onPage(int i) {
    index = i;
    notifyListeners();
  }

  void next() => pages.nextPage(duration: XMotion.sheet, curve: XMotion.curve);
  void skip() => pages.animateToPage(last, duration: XMotion.sheet, curve: XMotion.curve);

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }
}

/// First launch only: 3 swipe cards, then a disclaimer that has to be accepted.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (_) => OnboardingController(PageController()),
        child: const _OnboardingView(),
      );
}

class _OnboardingView extends StatelessWidget {
  const _OnboardingView();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<OnboardingController>();
    return XScaffold(
      body: Column(children: [
        SizedBox(
          height: XSpace.minTouch + XSpace.s8,
          child: Align(
            alignment: Alignment.centerRight,
            child: c.onDisclaimer
                ? null
                : Padding(
                    padding: const EdgeInsets.only(right: XSpace.s8),
                    child: XTextButton(label: 'Skip', color: XColors.textMuted, onTap: c.skip),
                  ),
          ),
        ),
        Expanded(
          child: PageView(
            controller: c.pages,
            onPageChanged: c.onPage,
            children: [
              for (final card in _cards) _Page(icon: card.icon, line: card.line),
              const _Page(icon: LucideIcons.shieldCheck, title: 'Before you start', line: disclaimer),
            ],
          ),
        ),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i <= c.last; i++)
            Container(
              width: i == c.index ? XSpace.s20 : XSpace.s8,
              height: XSpace.s8,
              margin: const EdgeInsets.symmetric(horizontal: XSpace.s4),
              decoration: BoxDecoration(
                color: i == c.index ? XColors.text : XColors.surface3,
                borderRadius: XRadius.chipR,
              ),
            ),
        ]),
        Padding(
          padding: const EdgeInsets.all(XSpace.screenPad),
          child: c.onDisclaimer
              ? XButton(
                  label: 'I understand',
                  onPressed: () async {
                    await context.read<OnboardingFlag>().markDone();
                    if (context.mounted) context.go(Routes.login);
                  },
                )
              : XButton(label: 'Next', onPressed: c.next),
        ),
      ]),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.icon, required this.line, this.title});
  final IconData icon;
  final String line;
  final String? title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(XSpace.s32),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            padding: const EdgeInsets.all(XSpace.s24),
            decoration: const BoxDecoration(color: XColors.surface2, shape: BoxShape.circle),
            child: Icon(icon, size: XIcon.xl, color: XColors.info),
          ),
          const SizedBox(height: XSpace.s32),
          if (title != null) ...[Text(title!, style: XText.h2), const SizedBox(height: XSpace.s12)],
          Text(line, textAlign: TextAlign.center, style: title == null ? XText.h1 : XText.bodyL),
        ]),
      );
}

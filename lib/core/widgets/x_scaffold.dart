import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

/// bg color, safe area, and a slot for the offline banner on top.
class XScaffold extends StatelessWidget {
  const XScaffold({
    super.key,
    required this.body,
    this.banner,
    this.bottom,
    this.appBar,
  });

  final Widget body;
  final Widget? banner;
  final Widget? bottom;
  final PreferredSizeWidget? appBar;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: XColors.bg,
        appBar: appBar,
        bottomNavigationBar: bottom,
        body: SafeArea(
          bottom: bottom == null,
          child: Column(
            children: [
              ?banner,
              Expanded(child: body),
            ],
          ),
        ),
      );
}

/// "You're offline. Showing saved data." — goes in XScaffold.banner.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        color: XColors.surface2,
        padding: const EdgeInsets.symmetric(vertical: XSpace.s8, horizontal: XSpace.s16),
        child: const Text(
          "You're offline. Showing saved data.",
          textAlign: TextAlign.center,
          style: XText.label,
        ),
      );
}

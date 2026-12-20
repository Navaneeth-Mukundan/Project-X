import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

/// Title + small count line on the left, one round action on the right.
/// Top of the Watchlist and Alerts tabs.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.title, this.subtitle, this.action});
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: XText.h1),
            if (subtitle != null) Text(subtitle!, style: XText.label.copyWith(color: XColors.textMuted)),
          ]),
        ),
        ?action,
      ]);
}

/// Standard side padding + top gap for a tab's header.
const screenHeaderPadding = EdgeInsets.fromLTRB(XSpace.screenPad, XSpace.s12, XSpace.screenPad, 0);

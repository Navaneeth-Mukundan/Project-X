import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';
import 'x_scaffold.dart';

/// Frame for any plain page: optional back arrow, a title, one line under it,
/// then the content. Scrolls (and dodges the keyboard). Used by the sign-in
/// screens and every Profile page.
class XPageScaffold extends StatelessWidget {
  const XPageScaffold({
    super.key,
    required this.title,
    this.line,
    required this.children,
    this.onBack,
  });
  final String title;
  final String? line;
  final List<Widget> children;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => XScaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(XSpace.screenPad),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (onBack != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        tooltip: 'Back',
                        onPressed: onBack,
                        icon: const Icon(LucideIcons.arrowLeft, size: XIcon.md, color: XColors.text),
                      ),
                    ),
                  const SizedBox(height: XSpace.s16),
                  Text(title, style: XText.h1),
                  if (line != null) ...[
                    const SizedBox(height: XSpace.s8),
                    Text(line!, style: XText.body.copyWith(color: XColors.textMuted)),
                  ],
                  const SizedBox(height: XSpace.s24),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      );
}

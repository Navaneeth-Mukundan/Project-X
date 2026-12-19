import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

/// 28 top radius, drag handle. Used for all detail sheets.
class XBottomSheet extends StatelessWidget {
  const XBottomSheet({super.key, required this.child, this.title});
  final Widget child;
  final String? title;

  static Future<T?> show<T>(BuildContext context, {required Widget child, String? title}) =>
      showModalBottomSheet<T>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        sheetAnimationStyle: AnimationStyle(
          duration: XMotion.sheet, reverseDuration: XMotion.sheet, curve: XMotion.curve,
        ),
        builder: (_) => XBottomSheet(title: title, child: child),
      );

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(color: XColors.surface, borderRadius: XRadius.sheetR),
        padding: EdgeInsets.fromLTRB(
            XSpace.s20, XSpace.s12, XSpace.s20, XSpace.s24 + MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: XColors.surface3, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: XSpace.s16),
            if (title != null) ...[Text(title!, style: XText.h2), const SizedBox(height: XSpace.s12)],
            child,
          ]),
        ),
      );
}

abstract final class XSnack {
  static void show(BuildContext context, String message, {String? undoLabel, VoidCallback? onUndo}) {
    final m = ScaffoldMessenger.of(context);
    m.hideCurrentSnackBar();
    m.showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: XColors.surface3,
      shape: RoundedRectangleBorder(borderRadius: XRadius.buttonR),
      content: Text(message, style: XText.body.copyWith(color: XColors.text)),
      action: onUndo == null
          ? null
          : SnackBarAction(label: undoLabel ?? 'Undo', textColor: XColors.info, onPressed: onUndo),
    ));
  }
}

/// ⓘ that opens a glossary term. Real glossary arrives in M11; [onTap] is the hook.
class InfoDot extends StatelessWidget {
  const InfoDot({super.key, required this.term, this.onTap});
  final String term;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true, label: 'What is $term?',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap ??
              () => XBottomSheet.show(context,
                  title: term, child: const Text('Glossary coming in a later step.', style: XText.body)),
          child: const SizedBox(
            width: XSpace.minTouch, height: XSpace.minTouch,
            child: Icon(LucideIcons.info, size: 16, color: XColors.textFaint),
          ),
        ),
      );
}

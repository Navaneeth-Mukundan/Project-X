import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';

/// Swipe left to delete: red background with a bin, rounded like a card.
/// The caller removes the item in [onDismissed] and offers Undo.
class XSwipeToDelete extends StatelessWidget {
  const XSwipeToDelete({
    super.key,
    required this.dismissKey,
    required this.onDismissed,
    required this.child,
    this.label = 'Remove',
  });

  final Object dismissKey;
  final VoidCallback onDismissed;
  final Widget child;
  final String label;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: XRadius.cardR,
        child: Dismissible(
          key: ValueKey('dismiss-$dismissKey'),
          direction: DismissDirection.endToStart,
          background: Container(
            color: XColors.badBg,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: XSpace.s20),
            child: Icon(LucideIcons.trash2, color: XColors.bad, semanticLabel: label),
          ),
          onDismissed: (_) => onDismissed(),
          child: child,
        ),
      );
}

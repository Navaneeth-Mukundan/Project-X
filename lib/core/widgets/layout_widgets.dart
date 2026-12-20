import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';
import '../network/api_error.dart';
import 'x_button.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.actionLabel, this.onAction});
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: Text(title, style: XText.h2)),
        if (actionLabel != null)
          GestureDetector(
            onTap: onAction,
            behavior: HitTestBehavior.opaque,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: XSpace.minTouch),
              child: Align(
                alignment: Alignment.centerRight,
                widthFactor: 1,
                child: Text(actionLabel!, style: XText.label.copyWith(color: XColors.info)),
              ),
            ),
          ),
      ]);
}

/// Wrap loading content: widgets inside render as shimmering shapes.
class XSkeleton extends StatelessWidget {
  const XSkeleton({super.key, required this.loading, required this.child});
  final bool loading;
  final Widget child;

  @override
  Widget build(BuildContext context) => Skeletonizer(
        enabled: loading,
        effect: const ShimmerEffect(
          baseColor: XColors.surface2, highlightColor: XColors.surface3,
          duration: Duration(milliseconds: 1400),
        ),
        child: child,
      );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.icon = LucideIcons.inbox,
  });
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => _Centered(
        icon: icon, message: message, actionLabel: actionLabel, onAction: onAction);
}

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, this.message = 'Something went wrong. Please try again.', this.onRetry});

  /// Message in plain words for whatever was thrown.
  ErrorState.fromError(Object? error, {super.key, this.onRetry}) : message = AppException.from(error).userMessage;

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => _Centered(
        icon: LucideIcons.cloudOff, message: message,
        actionLabel: onRetry == null ? null : 'Try again', onAction: onRetry);
}

class _Centered extends StatelessWidget {
  const _Centered({required this.icon, required this.message, this.actionLabel, this.onAction});
  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(XSpace.s32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 28, color: XColors.textMuted),
            const SizedBox(height: XSpace.s12),
            Text(message, textAlign: TextAlign.center, style: XText.body),
            if (actionLabel != null) ...[
              const SizedBox(height: XSpace.s20),
              XButton(label: actionLabel!, onPressed: onAction, kind: XButtonKind.secondary, expand: false),
            ],
          ]),
        ),
      );
}

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';
import 'page_scaffold.dart';
import 'x_text_field.dart';

/// Shared frame for the sign-in family. Same as [XPageScaffold].
class AuthScaffold extends XPageScaffold {
  const AuthScaffold({super.key, required super.title, super.line, required super.children, super.onBack});
}

/// A line with "or" in the middle.
class OrDivider extends StatelessWidget {
  const OrDivider({super.key});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Expanded(child: Divider(color: XColors.surface3)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: XSpace.s12),
        child: Text(
          'or',
          style: XText.label.copyWith(color: XColors.textMuted),
        ),
      ),
      const Expanded(child: Divider(color: XColors.surface3)),
    ],
  );
}

/// Password input with a show/hide eye.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.hint = 'Password',
    this.errorText,
    this.textInputAction,
    this.onSubmitted,
    this.enabled = true,
    this.newPassword = false,
  });
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hint;
  final String? errorText;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final bool newPassword;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => XTextField(
    controller: widget.controller,
    onChanged: widget.onChanged,
    hint: widget.hint,
    errorText: widget.errorText,
    obscureText: _hidden,
    enabled: widget.enabled,
    textInputAction: widget.textInputAction,
    onSubmitted: widget.onSubmitted,
    autofillHints: [
      widget.newPassword ? AutofillHints.newPassword : AutofillHints.password,
    ],
    semanticLabel: widget.hint,
    suffix: ExcludeFocus(
      child: IconButton(
        tooltip: _hidden ? 'Show password' : 'Hide password',
        onPressed: () => setState(() => _hidden = !_hidden),
        icon: Icon(
          _hidden ? LucideIcons.eye : LucideIcons.eyeOff,
          size: XIcon.md,
          color: XColors.textMuted,
        ),
      ),
    ),
  );
}

/// Checkbox with a line of text beside it. The whole row is the tap target.
class XCheckRow extends StatelessWidget {
  const XCheckRow({
    super.key,
    required this.checked,
    required this.onChanged,
    required this.text,
  });
  final bool checked;
  final ValueChanged<bool> onChanged;
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: checked,
    label: text,
    child: InkWell(
      onTap: () => onChanged(!checked),
      borderRadius: XRadius.buttonR,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: XSpace.minTouch),
        child: Row(
          children: [
            Icon(
              checked ? LucideIcons.squareCheck : LucideIcons.square,
              size: XIcon.md,
              color: checked ? XColors.info : XColors.textMuted,
            ),
            const SizedBox(width: XSpace.s10),
            Expanded(
              child: Text(
                text,
                style: XText.label.copyWith(color: XColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Red error line under a form.
class FormError extends StatelessWidget {
  const FormError(this.message, {super.key});
  final String message;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: XSpace.s12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(LucideIcons.circleAlert, size: XIcon.sm, color: XColors.bad),
        const SizedBox(width: XSpace.s8),
        Expanded(
          child: Text(message, style: XText.label.copyWith(color: XColors.bad)),
        ),
      ],
    ),
  );
}

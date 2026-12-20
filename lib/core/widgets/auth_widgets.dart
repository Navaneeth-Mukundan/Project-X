import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';
import 'x_scaffold.dart';
import 'x_text_field.dart';

/// Shared frame for the sign-in family: optional back arrow, a title, one
/// line under it, then the form. Scrolls when the keyboard is up.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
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
                    icon: const Icon(
                      LucideIcons.arrowLeft,
                      size: XIcon.md,
                      color: XColors.text,
                    ),
                  ),
                ),
              const SizedBox(height: XSpace.s16),
              Text(title, style: XText.h1),
              if (line != null) ...[
                const SizedBox(height: XSpace.s8),
                Text(
                  line!,
                  style: XText.body.copyWith(color: XColors.textMuted),
                ),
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

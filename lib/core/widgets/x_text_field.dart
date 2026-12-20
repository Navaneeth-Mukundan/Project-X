import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/colors.dart';
import '../theme/spacing.dart';
import '../theme/typography.dart';

/// Single-line input on surface2 (same look as the search bar), with an
/// optional prefix like ₹ and an error line underneath.
class XTextField extends StatelessWidget {
  const XTextField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.hint,
    this.prefix,
    this.errorText,
    this.keyboardType,
    this.inputFormatters,
    this.semanticLabel,
    this.obscureText = false,
    this.suffix,
    this.textInputAction,
    this.onSubmitted,
    this.autofillHints,
    this.enabled = true,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? hint;
  final String? prefix;
  final String? errorText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? semanticLabel;
  final bool obscureText;
  final Widget? suffix;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;
  final bool enabled;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: XSpace.s16),
          decoration: BoxDecoration(
            color: XColors.surface2,
            borderRadius: XRadius.buttonR,
            border: errorText == null ? null : Border.all(color: XColors.bad),
          ),
          child: Row(children: [
            if (prefix != null) ...[
              Text(prefix!, style: XText.bodyL.copyWith(color: XColors.textMuted)),
              const SizedBox(width: XSpace.s8),
            ],
            Expanded(
              child: Semantics(
                label: semanticLabel,
                textField: true,
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  keyboardType: keyboardType,
                  obscureText: obscureText,
                  enabled: enabled,
                  textInputAction: textInputAction,
                  onSubmitted: onSubmitted,
                  autofillHints: autofillHints,
                  textCapitalization: textCapitalization,
                  enableSuggestions: !obscureText,
                  autocorrect: !obscureText,
                  inputFormatters: inputFormatters,
                  style: XText.bodyL.copyWith(color: XColors.text),
                  cursorColor: XColors.info,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isCollapsed: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: XSpace.s14),
                    hintText: hint,
                    hintStyle: XText.bodyL.copyWith(color: XColors.textMuted),
                  ),
                ),
              ),
            ),
            ?suffix,
          ]),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: XSpace.s6),
            child: Text(errorText!, style: XText.label.copyWith(color: XColors.bad)),
          ),
      ]);
}

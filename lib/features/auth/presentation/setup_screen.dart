import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/storage/prefs.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/widgets.dart';
import 'setup_controller.dart';

/// Only for new accounts. Name (filled in for you) and an optional
/// "How do you invest?". Used for future personalisation; skippable.
class SetupScreen extends StatelessWidget {
  const SetupScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (ctx) => SetupController(ctx.read<AuthService>(), ctx.read<PrefsStore>()),
        child: const _SetupView(),
      );
}

class _SetupView extends StatefulWidget {
  const _SetupView();
  @override
  State<_SetupView> createState() => _SetupViewState();
}

class _SetupViewState extends State<_SetupView> {
  late final _name = TextEditingController(text: context.read<SetupController>().name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<SetupController>();
    return AuthScaffold(
      title: 'Welcome to Project X',
      line: 'Two quick things. You can skip both.',
      children: [
        Text('What should we call you?', style: XText.label.copyWith(color: XColors.textMuted)),
        const SizedBox(height: XSpace.s8),
        XTextField(
          controller: _name,
          onChanged: c.setName,
          hint: 'Your name',
          semanticLabel: 'Your name',
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.name],
          errorText: c.nameError,
          enabled: !c.busy,
        ),
        const SizedBox(height: XSpace.s24),
        Text('How do you invest?', style: XText.label.copyWith(color: XColors.textMuted)),
        const SizedBox(height: XSpace.s8),
        Wrap(spacing: XSpace.s8, runSpacing: XSpace.s8, children: [
          for (final l in InvestorLevel.values)
            XChip(
              selected: c.level == l,
              onTap: () => c.pick(l),
              child: Text(l.label, style: XText.label.copyWith(color: XColors.text, fontWeight: FontWeight.w600)),
            ),
        ]),
        if (c.needsTerms) ...[
          const SizedBox(height: XSpace.s24),
          XCheckRow(checked: c.accepted, onChanged: c.setAccepted, text: 'I accept the Terms and the Privacy Policy'),
          if (c.acceptError != null)
            Text(c.acceptError!, style: XText.label.copyWith(color: XColors.bad)),
        ],
        const SizedBox(height: XSpace.s24),
        if (c.error != null) FormError(c.error!),
        XButton(label: 'Continue', loading: c.busy, onPressed: c.busy ? null : c.save),
        const SizedBox(height: XSpace.s8),
        Center(child: XTextButton(label: 'Skip', color: XColors.textMuted, onTap: c.skip)),
      ],
    );
  }
}

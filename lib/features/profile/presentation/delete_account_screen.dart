import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/auth/session_service.dart';
import '../../../core/router/nav.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/widgets.dart';
import 'delete_account_controller.dart';

/// Profile → Delete account (required by the stores). Type DELETE; email
/// accounts also re-enter the password, Google accounts sign in again.
class DeleteAccountScreen extends StatelessWidget {
  const DeleteAccountScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (ctx) => DeleteAccountController(ctx.read<AuthService>(), ctx.read<SessionService>()),
        child: const _DeleteView(),
      );
}

class _DeleteView extends StatefulWidget {
  const _DeleteView();
  @override
  State<_DeleteView> createState() => _DeleteViewState();
}

class _DeleteViewState extends State<_DeleteView> {
  final _typed = TextEditingController(), _password = TextEditingController();

  @override
  void dispose() {
    _typed.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DeleteAccountController>();
    return XPageScaffold(
      title: 'Delete account',
      line: 'This removes your account, watchlist and alerts for good. It cannot be undone.',
      onBack: () => context.backOr(Routes.profile),
      children: [
        Text('Type ${DeleteAccountController.word} to confirm', style: XText.label.copyWith(color: XColors.textMuted)),
        const SizedBox(height: XSpace.s8),
        XTextField(
          controller: _typed,
          onChanged: c.setTyped,
          hint: DeleteAccountController.word,
          semanticLabel: 'Type DELETE to confirm',
          textCapitalization: TextCapitalization.characters,
          errorText: c.typedError,
          enabled: !c.busy,
          autofillHints: const [],
        ),
        const SizedBox(height: XSpace.s16),
        if (c.needsPassword) ...[
          Text('Enter your password', style: XText.label.copyWith(color: XColors.textMuted)),
          const SizedBox(height: XSpace.s8),
          PasswordField(
            controller: _password,
            onChanged: c.setPassword,
            errorText: c.passwordError,
            enabled: !c.busy,
            textInputAction: TextInputAction.done,
          ),
        ] else
          const XNote(
            icon: LucideIcons.shieldCheck,
            text: 'We will ask you to sign in with Google once more, to make sure it is you.',
          ),
        const SizedBox(height: XSpace.s24),
        if (c.error != null) FormError(c.error!),
        XButton(
          label: 'Delete my account',
          kind: XButtonKind.danger,
          loading: c.busy,
          onPressed: (c.busy || !c.confirmed) ? null : c.delete,
        ),
        const SizedBox(height: XSpace.s8),
        XButton(label: 'Keep my account', kind: XButtonKind.ghost, onPressed: c.busy ? null : () => context.backOr(Routes.profile)),
      ],
    );
  }
}

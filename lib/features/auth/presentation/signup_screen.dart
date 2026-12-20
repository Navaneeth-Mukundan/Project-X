import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/validators.dart';
import 'signup_controller.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (ctx) => SignUpController(ctx.read<AuthService>()),
        child: const _SignUpView(),
      );
}

class _SignUpView extends StatefulWidget {
  const _SignUpView();
  @override
  State<_SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<_SignUpView> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Color _strengthColor(PasswordStrength s) => switch (s) {
        PasswordStrength.tooShort => XColors.textMuted,
        PasswordStrength.okay => XColors.watch,
        PasswordStrength.strong => XColors.good,
      };

  @override
  Widget build(BuildContext context) {
    final c = context.watch<SignUpController>();
    final busy = c.busy;
    return AuthScaffold(
      title: 'Create your account',
      line: 'It takes a minute. We will email you a link to confirm your address.',
      onBack: () => context.pop(),
      children: [
        XTextField(
          controller: _name,
          onChanged: c.setName,
          hint: 'Your name',
          semanticLabel: 'Your name',
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.name],
          errorText: c.nameError,
          enabled: !busy,
        ),
        const SizedBox(height: XSpace.s12),
        XTextField(
          controller: _email,
          onChanged: c.setEmail,
          hint: 'Email',
          semanticLabel: 'Email',
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          errorText: c.emailError,
          enabled: !busy,
        ),
        const SizedBox(height: XSpace.s12),
        PasswordField(
          controller: _password,
          onChanged: c.setPassword,
          hint: 'Password (8+ characters)',
          errorText: c.passwordError,
          textInputAction: TextInputAction.next,
          newPassword: true,
          enabled: !busy,
        ),
        if (c.hint.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: XSpace.s6),
            child: Text(c.hint, style: XText.label.copyWith(color: _strengthColor(c.strength))),
          ),
        const SizedBox(height: XSpace.s12),
        PasswordField(
          controller: _confirm,
          onChanged: c.setConfirm,
          hint: 'Confirm password',
          errorText: c.confirmError,
          textInputAction: TextInputAction.done,
          newPassword: true,
          enabled: !busy,
        ),
        const SizedBox(height: XSpace.s8),
        XCheckRow(
          checked: c.accepted,
          onChanged: busy ? (_) {} : c.setAccepted,
          text: 'I accept the Terms and the Privacy Policy',
        ),
        if (c.acceptError != null)
          Padding(
            padding: const EdgeInsets.only(bottom: XSpace.s8),
            child: Text(c.acceptError!, style: XText.label.copyWith(color: XColors.bad)),
          ),
        const SizedBox(height: XSpace.s8),
        if (c.error != null) FormError(c.error!),
        if (c.failure == AuthFailure.emailInUse)
          Align(alignment: Alignment.centerLeft, child: XTextButton(label: 'Log in instead', onTap: () => context.pop())),
        XButton(label: 'Create account', loading: busy, onPressed: busy ? null : c.submit),
      ],
    );
  }
}

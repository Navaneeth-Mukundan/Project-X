import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/widgets.dart';
import 'login_controller.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (ctx) => LoginController(ctx.read<AuthService>()),
        child: const _LoginView(),
      );
}

class _LoginView extends StatefulWidget {
  const _LoginView();
  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<LoginController>();
    return AuthScaffold(
      title: 'Welcome back',
      line: 'Log in to see your stocks and alerts.',
      children: [
        XButton(
          label: 'Continue with Google',
          kind: XButtonKind.secondary,
          onPressed: c.busy ? null : c.google,
        ),
        // Apple sign-in is hidden until the iOS app exists.
        const SizedBox(height: XSpace.s16),
        const OrDivider(),
        const SizedBox(height: XSpace.s16),
        XTextField(
          controller: _email,
          onChanged: c.setEmail,
          hint: 'Email',
          semanticLabel: 'Email',
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          errorText: c.emailError,
          enabled: !c.busy,
        ),
        const SizedBox(height: XSpace.s12),
        PasswordField(
          controller: _password,
          onChanged: c.setPassword,
          errorText: c.passwordError,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => c.submit(),
          enabled: !c.busy,
        ),
        Align(
          alignment: Alignment.centerRight,
          child: XTextButton(label: 'Forgot password?', onTap: () => context.push(Routes.forgotPassword)),
        ),
        if (c.error != null) FormError(c.error!),
        XButton(label: 'Log in', loading: c.busy, onPressed: c.busy ? null : c.submit),
        const SizedBox(height: XSpace.s16),
        Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [
          Text('New here? ', style: XText.body.copyWith(color: XColors.textMuted)),
          XTextButton(label: 'Create account', onTap: () => context.push(Routes.signup)),
        ]),
      ],
    );
  }
}

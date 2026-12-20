import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/widgets/widgets.dart';
import 'forgot_controller.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (ctx) => ForgotPasswordController(ctx.read<AuthService>()),
        child: const _ForgotView(),
      );
}

class _ForgotView extends StatefulWidget {
  const _ForgotView();
  @override
  State<_ForgotView> createState() => _ForgotViewState();
}

class _ForgotViewState extends State<_ForgotView> {
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ForgotPasswordController>();
    if (c.sent) {
      return AuthScaffold(
        title: 'Check your inbox',
        line: 'If ${c.email.trim()} has an account, a link to reset the password is on its way.',
        onBack: () => context.pop(),
        children: [XButton(label: 'Back to log in', onPressed: () => context.pop())],
      );
    }
    return AuthScaffold(
      title: 'Reset your password',
      line: 'Enter your email and we will send you a link to choose a new password.',
      onBack: () => context.pop(),
      children: [
        XTextField(
          controller: _email,
          onChanged: c.setEmail,
          hint: 'Email',
          semanticLabel: 'Email',
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => c.submit(),
          autofillHints: const [AutofillHints.email],
          errorText: c.emailError,
          enabled: !c.busy,
        ),
        const SizedBox(height: XSpace.s16),
        if (c.error != null) FormError(c.error!),
        XButton(label: 'Send reset link', loading: c.busy, onPressed: c.busy ? null : c.submit),
      ],
    );
  }
}

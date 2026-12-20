import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/widgets.dart';
import 'verify_email_controller.dart';

class VerifyEmailScreen extends StatelessWidget {
  const VerifyEmailScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (ctx) => VerifyEmailController(ctx.read<AuthService>()),
        child: const _VerifyView(),
      );
}

class _VerifyView extends StatelessWidget {
  const _VerifyView();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<VerifyEmailController>();
    return AuthScaffold(
      title: 'Check your inbox',
      line: 'We sent a link to ${c.email}. Open it to confirm your email, then come back here.',
      children: [
        if (c.notice != null) ...[XNote(text: c.notice!), const SizedBox(height: XSpace.s12)],
        if (c.error != null) FormError(c.error!),
        XButton(label: "I've verified", loading: c.busy, onPressed: c.busy ? null : c.checkVerified),
        const SizedBox(height: XSpace.s12),
        XButton(
          label: c.secondsLeft > 0 ? 'Resend email (${c.secondsLeft}s)' : 'Resend email',
          kind: XButtonKind.secondary,
          onPressed: c.canResend ? c.resend : null,
        ),
        const SizedBox(height: XSpace.s16),
        Center(child: XTextButton(label: 'Skip for now', color: XColors.textMuted, onTap: c.skip)),
        Text(
          'You can browse while unverified. Alerts and notifications need a verified email.',
          textAlign: TextAlign.center,
          style: XText.caption.copyWith(color: XColors.textMuted),
        ),
      ],
    );
  }
}

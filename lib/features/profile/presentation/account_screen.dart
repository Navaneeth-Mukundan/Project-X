import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/auth/auth_service.dart';
import '../../../core/router/nav.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/spacing.dart';
import '../../../core/theme/typography.dart';
import '../../../core/widgets/widgets.dart';
import '../../auth/domain/validators.dart';
import 'account_controller.dart';
import 'change_password_controller.dart';

/// Profile → Account: edit name, see how you sign in, change password.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (ctx) => AccountController(ctx.read<AuthService>()),
        child: const _AccountView(),
      );
}

class _AccountView extends StatefulWidget {
  const _AccountView();
  @override
  State<_AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends State<_AccountView> {
  late final _name = TextEditingController(text: context.read<AccountController>().name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AccountController>();
    final user = context.watch<AuthService>().user;
    final google = user?.method == SignInMethod.google;
    return XPageScaffold(
      title: 'Account',
      onBack: () => context.backOr(Routes.profile),
      children: [
        Text('Name', style: XText.label.copyWith(color: XColors.textMuted)),
        const SizedBox(height: XSpace.s8),
        XTextField(
          controller: _name,
          onChanged: c.setName,
          hint: 'Your name',
          semanticLabel: 'Your name',
          textCapitalization: TextCapitalization.words,
          errorText: c.nameError,
          enabled: !c.busy,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: XSpace.s12),
        if (c.error != null) FormError(c.error!),
        XButton(
          label: c.saved ? 'Saved' : 'Save name',
          loading: c.busy,
          onPressed: (c.busy || !c.hasChanges) ? null : () async {
            if (await c.save() && context.mounted) XSnack.show(context, 'Name saved');
          },
        ),
        const SizedBox(height: XSpace.s24),
        SettingsSection(title: 'Sign-in', children: [
          SettingsRow(icon: LucideIcons.mail, title: 'Email', value: user?.email ?? ''),
          SettingsRow(
            icon: google ? LucideIcons.globe : LucideIcons.keyRound,
            title: 'Sign-in method',
            value: google ? 'Google' : 'Email and password',
          ),
          if (!google)
            SettingsRow(
              icon: LucideIcons.lock,
              title: 'Change password',
              onTap: () => context.push(Routes.profileChangePassword),
            ),
        ]),
      ],
    );
  }
}

/// Profile → Account → Change password (email accounts only).
class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (ctx) => ChangePasswordController(ctx.read<AuthService>()),
        child: const _ChangePasswordView(),
      );
}

class _ChangePasswordView extends StatefulWidget {
  const _ChangePasswordView();
  @override
  State<_ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends State<_ChangePasswordView> {
  final _current = TextEditingController(), _next = TextEditingController(), _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<ChangePasswordController>();
    return XPageScaffold(
      title: 'Change password',
      line: 'Enter your current password first, then choose a new one.',
      onBack: () => context.backOr(Routes.profileAccount),
      children: [
        PasswordField(
          controller: _current,
          onChanged: c.setCurrent,
          hint: 'Current password',
          errorText: c.currentError,
          enabled: !c.busy,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: XSpace.s12),
        PasswordField(
          controller: _next,
          onChanged: c.setNext,
          hint: 'New password',
          errorText: c.nextError,
          enabled: !c.busy,
          newPassword: true,
          textInputAction: TextInputAction.next,
        ),
        if (c.hint.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: XSpace.s6),
            child: Text(
              c.hint,
              style: XText.label.copyWith(
                color: c.strength == PasswordStrength.strong ? XColors.good : XColors.textMuted,
              ),
            ),
          ),
        const SizedBox(height: XSpace.s12),
        PasswordField(
          controller: _confirm,
          onChanged: c.setConfirm,
          hint: 'Confirm new password',
          errorText: c.confirmError,
          enabled: !c.busy,
          newPassword: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(c),
        ),
        const SizedBox(height: XSpace.s20),
        if (c.error != null) FormError(c.error!),
        XButton(label: 'Change password', loading: c.busy, onPressed: c.busy ? null : () => _submit(c)),
      ],
    );
  }

  Future<void> _submit(ChangePasswordController c) async {
    final messenger = context;
    if (await c.submit() && messenger.mounted) {
      XSnack.show(messenger, 'Password changed');
      messenger.backOr(Routes.profileAccount);
    }
  }
}

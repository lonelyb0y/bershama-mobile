import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/figma_screen_scaffold.dart';
import '../../l10n/app_strings.dart';
import '../../models/app_user.dart';
import '../../models/role.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _organization = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  var _hidePassword = true;
  var _hideConfirm = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _organization.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  String? _nameValidator(String? value) =>
      (value ?? '').trim().isEmpty ? 'Full name is required.' : null;

  String? _emailValidator(String? value) {
    final email = (value ?? '').trim();
    if (email.isEmpty) return 'Work email is required.';
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
        ? null
        : 'Enter a valid email.';
  }

  String? _organizationValidator(String? value) =>
      (value ?? '').trim().isEmpty ? 'Organization name is required.' : null;

  String? _phoneValidator(String? value) {
    final phone = (value ?? '').trim();
    if (phone.isEmpty) return 'Phone number is required.';
    return RegExp(r'^[+0-9][0-9 ()-]{6,}$').hasMatch(phone)
        ? null
        : 'Enter a valid phone number.';
  }

  String? _passwordValidator(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Password is required.';
    return password.length < 6
        ? 'Password must be at least 6 characters.'
        : null;
  }

  String? _confirmValidator(String? value) =>
      value != _password.text ? 'Passwords do not match.' : null;

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final user = AppUser(
      name: _name.text.trim(),
      email: _email.text.trim(),
      role: Role.pharmacyManager,
      workplace: _organization.text.trim(),
      id: 'demo-local',
    );
    Navigator.of(context)
        .pushReplacementNamed(AppRoutes.roleSelection, arguments: user);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final metadata = text.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    Widget toggle(bool hidden, VoidCallback onToggle) => IconButton(
      tooltip: context.tr(hidden ? 'Show password' : 'Hide password'),
      onPressed: onToggle,
      icon: Icon(
        hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
      ),
    );
    return FigmaScreenScaffold(
      eyebrow: 'COMMON · DEMO WORKSPACE',
      title: 'Create account',
      subtitle: 'Create your BERSHAMA account.',
      date: '',
      showBack: true,
      showNotifications: false,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenInset,
          AppSpacing.lg,
          AppSpacing.screenInset,
          AppSpacing.xl,
        ),
        children: <Widget>[
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AppTextField(
                  label: 'Full name',
                  hint: 'Enter your full name',
                  controller: _name,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    final error = _nameValidator(value);
                    return error == null ? null : context.tr(error);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Work email',
                  hint: 'name@example.com',
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    final error = _emailValidator(value);
                    return error == null ? null : context.tr(error);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Organization name',
                  hint: 'Enter organization name',
                  controller: _organization,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    final error = _organizationValidator(value);
                    return error == null ? null : context.tr(error);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Phone number',
                  hint: 'Enter phone number',
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    final error = _phoneValidator(value);
                    return error == null ? null : context.tr(error);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Password',
                  hint: 'Create a password',
                  controller: _password,
                  obscureText: _hidePassword,
                  textInputAction: TextInputAction.next,
                  suffixIcon: toggle(
                    _hidePassword,
                    () => setState(() => _hidePassword = !_hidePassword),
                  ),
                  validator: (value) {
                    final error = _passwordValidator(value);
                    return error == null ? null : context.tr(error);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Confirm password',
                  hint: 'Confirm your password',
                  controller: _confirm,
                  obscureText: _hideConfirm,
                  suffixIcon: toggle(
                    _hideConfirm,
                    () => setState(() => _hideConfirm = !_hideConfirm),
                  ),
                  validator: (value) {
                    final error = _confirmValidator(value);
                    return error == null ? null : context.tr(error);
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: AppButton(label: 'Create account', onPressed: _submit),
                ),
                const SizedBox(height: AppSpacing.sm),
                Center(
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(
                        context.tr('Already have an account?'),
                        style: metadata,
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(context.tr('Sign in')),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      Icons.lock_outline,
                      size: 14,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        context.tr('Secure account registration'),
                        style: text.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  context.tr(
                    'Demo only: this account lives in this session. Nothing is sent to a server.',
                  ),
                  style: metadata,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/figma_screen_scaffold.dart';
import '../../l10n/app_strings.dart';

/// 02 Sign in. Figma `11:11507`: dark `#040B1A` hero, Bershama logo,
/// email + password, remember me, forgot password, "Explore the demo workspace".
/// Form validation; demo mode; no backend.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _remember = false;

  @override
  void initState() {
    super.initState();
    // Figma demo account (no secrets stored).
    _email.text = 'mariam.adel@alshifa.example';
    _password.text = 'demo1234';
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _emailValidator(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Work email is required.';
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s)
        ? null
        : 'Enter a valid email.';
  }

  String? _passwordValidator(String? v) {
    final s = v ?? '';
    if (s.isEmpty) return 'Password is required.';
    return s.length < 6 ? 'Password must be at least 6 characters.' : null;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.roleSelection);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final ink = dark ? colors.onSurface : AppColors.ink;
    final slate = dark ? colors.onSurfaceVariant : AppColors.slate;
    final demoButton = AppButton(
      label: 'Continue as demo',
      variant: AppButtonVariant.secondary,
      onPressed: () =>
          Navigator.of(context).pushReplacementNamed(AppRoutes.roleSelection),
    );
    return FigmaScreenScaffold(
      heroColor: AppColors.deepNavy,
      eyebrow: 'BERSHAMA · SECURE ACCESS',
      title: 'Welcome to BERSHAMA',
      subtitle: 'Your supply chain, securely connected.',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenInset,
          AppSpacing.lg,
          AppSpacing.screenInset,
          AppSpacing.xl,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Center(child: AppLogo(height: 48)),
              const SizedBox(height: AppSpacing.xl),
              Text(context.tr('Sign in'), style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: 'Work email',
                hint: 'mariam.adel@alshifa.example',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  final error = _emailValidator(value);
                  return error == null ? null : context.tr(error);
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: 'Password',
                controller: _password,
                obscureText: true,
                validator: (value) {
                  final error = _passwordValidator(value);
                  return error == null ? null : context.tr(error);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: <Widget>[
                  Semantics(
                    label: context.tr('Remember me'),
                    child: Checkbox(
                      value: _remember,
                      onChanged: (v) => setState(() => _remember = v ?? false),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      context.tr('Remember me'),
                      style: TextStyle(fontSize: 14, color: ink),
                    ),
                  ),
                  TextButton(
                    style: dark
                        ? TextButton.styleFrom(foregroundColor: colors.tertiary)
                        : null,
                    onPressed: () => showAppSnackBar(
                      context,
                      'Demo mode: password reset is not available.',
                    ),
                    child: Text(context.tr('Forgot password?')),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(label: 'Sign in securely', onPressed: _submit),
              const SizedBox(height: AppSpacing.xl),
              Text(
                context.tr('Explore the demo workspace'),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: ink,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Populated training account. No real business or patient data.',
                style: TextStyle(fontSize: 14, color: slate),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (dark)
                Theme(
                  data: theme.copyWith(
                    outlinedButtonTheme: OutlinedButtonThemeData(
                      style: theme.outlinedButtonTheme.style?.copyWith(
                        foregroundColor: WidgetStatePropertyAll(
                          colors.tertiary,
                        ),
                      ),
                    ),
                  ),
                  child: demoButton,
                )
              else
                demoButton,
              const SizedBox(height: AppSpacing.sm),
              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      context.tr('New to Bershama?'),
                      style: theme.textTheme.bodyMedium,
                    ),
                    TextButton(
                      onPressed: () =>
                          Navigator.of(context).pushNamed(AppRoutes.signUp),
                      child: Text(context.tr('Create account')),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: Text(
                  'Encrypted access · Organization-managed accounts',
                  style: TextStyle(fontSize: 12, color: slate),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_logo.dart';
import '../../core/widgets/app_text_field.dart';

/// 02 Sign in. Form validation; **demo/mock auth, no backend**; demo accounts;
/// `Sign in securely` → 03. Signed out → here from 05.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _emailValidator(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Work email is required.';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s);
    return ok ? null : 'Enter a valid email.';
  }

  String? _passwordValidator(String? v) {
    final s = v ?? '';
    if (s.isEmpty) return 'Password is required.';
    if (s.length < 6) return 'Password must be at least 6 characters.';
    return null;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    // No backend; demo. Do not persist secrets.
    Navigator.of(context).pushReplacementNamed(AppRoutes.roleSelection);
  }

  void _demo() {
    // Demo mode: prefill + go straight to role selection.
    Navigator.of(context).pushReplacementNamed(AppRoutes.roleSelection);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.screenInset),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SizedBox(height: AppSpacing.xxl),
                const Center(child: AppLogo(height: 48)),
                const SizedBox(height: AppSpacing.xxl),
                Text('Sign in', style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Work email',
                  hint: 'mariam.adel@alshifa.example',
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  validator: _emailValidator,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Password',
                  controller: _password,
                  obscureText: true,
                  validator: _passwordValidator,
                ),
                const SizedBox(height: AppSpacing.xl),
                AppButton(label: 'Sign in securely', onPressed: _submit),
                const SizedBox(height: AppSpacing.sm),
                AppButton(label: 'Demo', variant: AppButtonVariant.secondary, onPressed: _demo),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Demo mode · no backend · pick a role next.',
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),              ],
            ),
          ),
        ),
      ),
    );
  }
}

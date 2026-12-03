import 'package:flutter/material.dart';

import '../services/app_scope.dart';
import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../utils/feedback.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_layout.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';
import '../widgets/password_strength_meter.dart';
import 'login_page.dart';

/// Page 2 — New Account page (Email, Password, Confirm Password).
class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);

    // 1) Validate: all fields filled, email format, passwords match.
    if (!(_formKey.currentState?.validate() ?? false)) {
      showAppSnackBar(
        context,
        'Please fix the highlighted fields.',
        isError: true,
      );
      return;
    }

    setState(() => _loading = true);
    final email = _email.text.trim();

    // 2) Create the account with Firebase Authentication.
    try {
      await AppScope.of(context).authService.register(
            email: email,
            password: _password.text,
          );
    } on AuthFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.message;
      });
      showAppSnackBar(context, e.message, isError: true);
      return;
    }

    if (!mounted) return;
    setState(() => _loading = false);
    showAppSnackBar(context, 'Account created successfully!');

    // 3) Success message, then go to the Login page.
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: const CircleAvatar(
          radius: 30,
          backgroundColor: AppColors.success,
          child: Icon(Icons.check_rounded, color: Colors.white, size: 34),
        ),
        title: const Text('Account created!'),
        content: Text(
          'Your LumiServe account for $email is ready. '
          'Please log in to continue.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Go to Login'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => LoginPage(initialEmail: email)),
    );
  }

  void _goToLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      badgeIcon: Icons.person_add_alt_1_rounded,
      title: 'Join LumiServe',
      subtitle: 'Create your free account to start managing services.',
      footer: AuthFooterLink(
        prompt: 'Already have an account?',
        action: 'Login',
        onTap: _goToLogin,
      ),
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'New user account',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              const Text(
                'All fields are required.',
                style: TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 20),
              if (_error != null) ...[
                StatusBanner(message: _error!),
                const SizedBox(height: 16),
              ],
              AppTextField(
                controller: _email,
                label: 'Email',
                hint: 'name@example.com',
                icon: Icons.alternate_email_rounded,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: Validators.email,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _password,
                label: 'Password',
                icon: Icons.lock_rounded,
                isPassword: true,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                validator: Validators.password,
                onChanged: (_) => setState(() {}),
              ),
              PasswordStrengthMeter(password: _password.text),
              const SizedBox(height: 16),
              AppTextField(
                controller: _confirm,
                label: 'Confirm Password',
                icon: Icons.lock_reset_rounded,
                isPassword: true,
                textInputAction: TextInputAction.done,
                validator: (value) =>
                    Validators.confirmPassword(value, _password.text),
                onFieldSubmitted: (_) => _register(),
              ),
              const SizedBox(height: 10),
              const Text(
                'Use at least 8 characters with letters and numbers.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                label: 'Create Account',
                icon: Icons.rocket_launch_rounded,
                isLoading: _loading,
                onPressed: _register,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

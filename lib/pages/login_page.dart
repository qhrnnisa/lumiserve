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
import 'service_page.dart';
import 'signup_page.dart';

/// Page 3 — Login page (Email, Password).
class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.initialEmail});

  /// Pre-filled after a successful sign-up.
  final String? initialEmail;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _email =
      TextEditingController(text: widget.initialEmail ?? '');
  final _password = TextEditingController();

  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _loading = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      await AppScope.of(context).authService.signIn(
            email: _email.text,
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

    // Success: go to the Service page and clear the back stack.
    showAppSnackBarOn(messenger, 'Welcome back! Login successful.');
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const ServicePage()),
      (route) => false,
    );
  }

  Future<void> _forgotPassword() async {
    if (Validators.email(_email.text) != null) {
      showAppSnackBar(
        context,
        'Enter your email above first, then tap "Forgot password?".',
        isError: true,
      );
      return;
    }
    try {
      await AppScope.of(context).authService.sendPasswordReset(_email.text);
      if (!mounted) return;
      showAppSnackBar(
        context,
        'Password reset link sent to ${_email.text.trim()}.',
      );
    } on AuthFailure catch (e) {
      if (!mounted) return;
      showAppSnackBar(context, e.message, isError: true);
    }
  }

  void _goToSignup() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const SignupPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      badgeIcon: Icons.lock_open_rounded,
      title: 'Welcome back',
      subtitle: 'Log in to view and manage your services.',
      footer: AuthFooterLink(
        prompt: 'New to LumiServe?',
        action: 'Create an account',
        onTap: _goToSignup,
      ),
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Sign in to your account',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              const Text(
                'Use the email and password you registered with.',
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
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                validator: Validators.loginPassword,
                onFieldSubmitted: (_) => _login(),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _loading ? null : _forgotPassword,
                  child: const Text('Forgot password?'),
                ),
              ),
              const SizedBox(height: 8),
              PrimaryButton(
                label: 'Login',
                icon: Icons.login_rounded,
                isLoading: _loading,
                onPressed: _login,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

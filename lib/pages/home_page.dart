import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/service_icons.dart';
import '../widgets/buttons.dart';
import '../widgets/common.dart';
import '../widgets/gradient_background.dart';
import 'login_page.dart';
import 'signup_page.dart';

/// Page 1 — Startup / Home page with "New User Account" and "Login".
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  /// Set with --dart-define-from-file=env.json (see env.example.json).
  static const String appEnv =
      String.fromEnvironment('APP_ENV', defaultValue: 'dev');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Keep content max 480 wide and centred on tablets / web.
              final sidePadding =
                  math.max(24.0, (constraints.maxWidth - 480) / 2);

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: sidePadding,
                  vertical: 20,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: math.max(0.0, constraints.maxHeight - 40),
                  ),
                  child: FadeSlideIn(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _TopBar(),
                        const _HeroSection(),
                        _ActionSection(appEnv: appEnv),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const AppLogo(),
        const SizedBox(width: 12),
        const Text(
          'LumiServe',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.3,
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'v1.0',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 28),
        const _HeroArt(),
        const SizedBox(height: 28),
        const Text(
          'Your services,\nbeautifully organised.',
          style: TextStyle(
            color: Colors.white,
            fontSize: 32,
            height: 1.15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Create an account, sign in securely and manage every service '
          'you offer — synced live with Firebase Cloud Firestore.',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.75),
            fontSize: 15,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 18),
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _FeaturePill(icon: Icons.lock_rounded, label: 'Secure login'),
            _FeaturePill(icon: Icons.cloud_done_rounded, label: 'Cloud sync'),
            _FeaturePill(icon: Icons.bolt_rounded, label: 'Real-time CRUD'),
          ],
        ),
      ],
    );
  }
}

/// Glowing centre logo with service icons floating around it.
class _HeroArt extends StatelessWidget {
  const _HeroArt();

  @override
  Widget build(BuildContext context) {
    final colors = ServicePalette.colors;
    return SizedBox(
      height: 220,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 210,
            height: 210,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
              gradient: RadialGradient(
                colors: [
                  Colors.white.withValues(alpha: 0.14),
                  Colors.white.withValues(alpha: 0.02),
                ],
              ),
            ),
          ),
          const AppLogo(size: 110),
          Align(
            alignment: const Alignment(-0.72, -0.85),
            child: _FloatingChip(icon: Icons.brush_rounded, color: colors[3]),
          ),
          Align(
            alignment: const Alignment(0.75, -0.6),
            child: _FloatingChip(icon: Icons.code_rounded, color: colors[0]),
          ),
          Align(
            alignment: const Alignment(-0.82, 0.7),
            child: _FloatingChip(icon: Icons.spa_rounded, color: colors[2]),
          ),
          Align(
            alignment: const Alignment(0.68, 0.9),
            child: _FloatingChip(
              icon: Icons.photo_camera_rounded,
              color: colors[4],
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingChip extends StatelessWidget {
  const _FloatingChip({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(icon, color: color),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.peach),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionSection extends StatelessWidget {
  const _ActionSection({required this.appEnv});

  final String appEnv;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 32),
        PrimaryButton(
          label: 'New User Account',
          icon: Icons.person_add_alt_1_rounded,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const SignupPage()),
          ),
        ),
        const SizedBox(height: 14),
        SecondaryButton(
          label: 'Login',
          icon: Icons.login_rounded,
          onDark: true,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const LoginPage()),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Powered by Firebase  ·  build: $appEnv',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.5),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

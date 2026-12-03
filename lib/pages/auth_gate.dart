import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/app_scope.dart';
import '../widgets/common.dart';
import '../widgets/gradient_background.dart';
import 'home_page.dart';
import 'service_page.dart';

/// Decides the first screen: Firebase keeps users signed in between
/// launches, so a signed-in user goes straight to the Service page and a
/// signed-out user sees the Home page.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Stream<User?> _authStream =
      AppScope.of(context).authService.authStateChanges();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashView();
        }
        // signed in -> services, otherwise -> home
        return snapshot.hasData ? const ServicePage() : const HomePage();
      },
    );
  }
}

/// Shown for a moment while Firebase restores the session.
class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: GradientBackground(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppLogo(size: 72),
              SizedBox(height: 18),
              Text(
                'LumiServe',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 28),
              CircularProgressIndicator(color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

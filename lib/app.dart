import 'package:flutter/material.dart';

import 'pages/auth_gate.dart';
import 'services/app_scope.dart';
import 'services/auth_service.dart';
import 'services/service_repository.dart';
import 'theme/app_theme.dart';

/// Root widget of LumiServe.
///
/// The Firebase services are passed in through the constructor (not read
/// from `.instance` inside the pages) so widget tests can inject
/// MockFirebaseAuth / FakeFirebaseFirestore instead of live Firebase.
class LumiServeApp extends StatelessWidget {
  const LumiServeApp({
    super.key,
    required this.authService,
    required this.repository,
    this.home,
  });

  final AuthService authService;
  final ServiceRepository repository;

  /// Optional start page (used by tests). Defaults to the [AuthGate].
  final Widget? home;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      authService: authService,
      repository: repository,
      child: MaterialApp(
        title: 'LumiServe',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: home ?? const AuthGate(),
      ),
    );
  }
}

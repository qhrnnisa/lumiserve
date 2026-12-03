import 'package:flutter/widgets.dart';

import 'auth_service.dart';
import 'service_repository.dart';

/// Makes the [AuthService] and [ServiceRepository] available to every page
/// (simple dependency injection without extra packages).
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.authService,
    required this.repository,
    required super.child,
  });

  final AuthService authService;
  final ServiceRepository repository;

  static AppScope of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found above this widget.');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      authService != oldWidget.authService ||
      repository != oldWidget.repository;
}

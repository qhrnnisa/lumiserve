import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiserve/app.dart';
import 'package:lumiserve/pages/home_page.dart';
import 'package:lumiserve/pages/login_page.dart';
import 'package:lumiserve/pages/service_page.dart';
import 'package:lumiserve/pages/signup_page.dart';
import 'package:lumiserve/services/auth_service.dart';
import 'package:lumiserve/services/service_repository.dart';

Widget buildApp({
  required Widget home,
  MockFirebaseAuth? auth,
  FakeFirebaseFirestore? db,
}) {
  return LumiServeApp(
    authService: AuthService(auth ?? MockFirebaseAuth()),
    repository: ServiceRepository(db ?? FakeFirebaseFirestore()),
    home: home,
  );
}

/// Phone-sized test screen so every button is on screen.
void usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

void main() {
  group('Home page', () {
    testWidgets('shows New User Account and Login buttons', (tester) async {
      usePhoneScreen(tester);
      await tester.pumpWidget(buildApp(home: const HomePage()));
      await tester.pumpAndSettle();

      expect(find.text('LumiServe'), findsOneWidget);
      expect(find.text('New User Account'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
    });

    testWidgets('New User Account opens the New Account page', (tester) async {
      usePhoneScreen(tester);
      await tester.pumpWidget(buildApp(home: const HomePage()));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('New User Account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New User Account'));
      await tester.pumpAndSettle();

      expect(find.byType(SignupPage), findsOneWidget);
    });

    testWidgets('Login opens the Login page', (tester) async {
      usePhoneScreen(tester);
      await tester.pumpWidget(buildApp(home: const HomePage()));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Login'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      expect(find.byType(LoginPage), findsOneWidget);
    });
  });

  testWidgets('Login shows validation errors for empty fields', (tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(buildApp(home: const LoginPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Login'));
    await tester.pump();

    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });

  testWidgets('New Account rejects mismatched passwords', (tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(buildApp(home: const SignupPage()));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'nica@example.com');
    await tester.enterText(fields.at(1), 'lumiServe7');
    await tester.enterText(fields.at(2), 'lumiServe8');
    await tester.tap(find.text('Create Account'));
    await tester.pump();

    expect(find.text('Passwords do not match'), findsOneWidget);
  });

  group('Service page', () {
    late MockFirebaseAuth auth;
    late FakeFirebaseFirestore db;

    setUp(() async {
      auth = MockFirebaseAuth(
        signedIn: true,
        mockUser: MockUser(uid: 'user-1', email: 'nica@example.com'),
      );
      db = FakeFirebaseFirestore();
      await db.collection('services').add({
        'ownerId': 'user-1',
        'title': 'Web Design',
        'description': 'Modern responsive websites for small businesses.',
        'iconKey': 'design',
        'colorValue': 0xFF5B3FD9,
      });
      await db.collection('services').add({
        'ownerId': 'someone-else',
        'title': 'Hidden Service',
        'description': 'Belongs to another user.',
        'iconKey': 'code',
        'colorValue': 0xFF2F80ED,
      });
    });

    testWidgets('reads and shows only the user\'s services', (tester) async {
      usePhoneScreen(tester);
      await tester.pumpWidget(
        buildApp(home: const ServicePage(), auth: auth, db: db),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Web Design'), findsOneWidget);
      expect(find.text('Hidden Service'), findsNothing);
      expect(find.byTooltip('Logout'), findsOneWidget);
    });

    testWidgets('delete asks for confirmation, then removes the item',
        (tester) async {
      usePhoneScreen(tester);
      await tester.pumpWidget(
        buildApp(home: const ServicePage(), auth: auth, db: db),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.byTooltip('Delete service'));
      await tester.pumpAndSettle();
      expect(find.text('Delete service?'), findsOneWidget);

      await tester.tap(find.text('Delete'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Web Design'), findsNothing);

      // Let the snack bar time out before the test ends.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });
  });
}

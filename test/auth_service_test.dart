import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumiserve/services/auth_service.dart';

/// Auth tests with MockFirebaseAuth — no live credentials.
void main() {
  test('register creates the user then signs out', () async {
    final auth = MockFirebaseAuth();
    final service = AuthService(auth);

    await service.register(email: 'nica@example.com', password: 'lumiServe7');

    expect(service.currentUser, isNull);
  });

  test('signIn returns the signed-in user', () async {
    final auth = MockFirebaseAuth(
      mockUser: MockUser(uid: 'user-1', email: 'nica@example.com'),
    );
    final service = AuthService(auth);

    final user = await service.signIn(
      email: 'nica@example.com',
      password: 'lumiServe7',
    );

    expect(user, isNotNull);
    expect(service.currentUser?.email, 'nica@example.com');
  });

  test('signOut clears the current user', () async {
    final auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'user-1', email: 'nica@example.com'),
    );
    final service = AuthService(auth);

    await service.signOut();

    expect(service.currentUser, isNull);
  });

  test('Firebase errors become friendly AuthFailure messages', () async {
    final auth = MockFirebaseAuth(
      authExceptions: AuthExceptions(
        signInWithEmailAndPassword:
            FirebaseAuthException(code: 'invalid-credential'),
      ),
    );
    final service = AuthService(auth);

    await expectLater(
      service.signIn(email: 'nica@example.com', password: 'wrong123'),
      throwsA(
        isA<AuthFailure>().having(
          (e) => e.message,
          'message',
          'Incorrect email or password. Please try again.',
        ),
      ),
    );
  });

  test('messageForCode covers the common codes', () {
    expect(AuthService.messageForCode('email-already-in-use'),
        contains('already exists'));
    expect(AuthService.messageForCode('network-request-failed'),
        contains('internet'));
    expect(AuthService.messageForCode('too-many-requests'),
        contains('Too many'));
  });
}

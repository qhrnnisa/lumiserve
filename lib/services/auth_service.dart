import 'package:firebase_auth/firebase_auth.dart';

/// A friendly, user-facing authentication error.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Wraps Firebase Authentication (Email/Password provider).
class AuthService {
  AuthService(this._auth);

  final FirebaseAuth _auth;

  /// Emits the signed-in user, or null after logout.
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  /// Registers a new account. Firebase signs new users in automatically,
  /// so we sign out right away and let the user log in with the new
  /// credentials on the Login page.
  Future<void> register({
    required String email,
    required String password,
  }) {
    return _guard(() async {
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await _auth.signOut();
    });
  }

  Future<User?> signIn({
    required String email,
    required String password,
  }) {
    return _guard(() async {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return credential.user;
    });
  }

  Future<void> sendPasswordReset(String email) {
    return _guard(() => _auth.sendPasswordResetEmail(email: email.trim()));
  }

  Future<void> signOut() => _auth.signOut();

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(messageForCode(e.code));
    } catch (_) {
      throw const AuthFailure('Something went wrong. Please try again.');
    }
  }

  /// Turns Firebase error codes into messages a user understands.
  static String messageForCode(String code) {
    switch (code) {
      case 'invalid-email':
        return 'The email address is badly formatted.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'INVALID_LOGIN_CREDENTIALS':
        return 'Incorrect email or password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists for this email. Try logging in.';
      case 'weak-password':
        return 'Password is too weak. Use 8+ characters with letters and numbers.';
      case 'operation-not-allowed':
        return 'Email/Password sign-in is not enabled in the Firebase Console.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'No internet connection. Check your network and try again.';
      default:
        return 'Authentication failed ($code). Please try again.';
    }
  }
}

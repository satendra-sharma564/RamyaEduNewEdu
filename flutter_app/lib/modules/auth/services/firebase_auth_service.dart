import 'package:firebase_auth/firebase_auth.dart';

class FirebaseAuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  /// Current logged-in user
  User? get currentUser => _firebaseAuth.currentUser;

  /// Authentication state changes
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  /// Login with email and password
  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Register with email and password
  Future<UserCredential> createAccount({
    required String email,
    required String password,
  }) async {
    return await _firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Get Firebase ID Token for backend authentication
  // Future<String?> getIdToken() async {
  //   return await _firebaseAuth.currentUser?.getIdToken();
  // }
  Future<String?> getIdToken({
    bool forceRefresh = false,
  }) async {
    return await _firebaseAuth.currentUser?.getIdToken(forceRefresh);
  }

  /// Send password reset email
  Future<void> sendPasswordResetEmail({
    required String email,
  }) async {
    await _firebaseAuth.sendPasswordResetEmail(
      email: email.trim(),
    );
  }

  /// Logout
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}

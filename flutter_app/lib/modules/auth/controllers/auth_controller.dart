import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../models/auth_me_response.dart';
import '../services/auth_repository.dart';
import '../services/firebase_auth_service.dart';

class AuthController extends GetxController {
  final FirebaseAuthService _authService = FirebaseAuthService();
  final AuthRepository _authRepository = AuthRepository();

  final isLoading = false.obs;
  final errorMessage = ''.obs;

  final currentUser = Rxn<User>();
  final backendUser = Rxn<AuthUserModel>();
  final subscriptionAccess = Rxn<SubscriptionAccessInfo>();

  final isBackendVerified = false.obs;

  @override
  void onInit() {
    super.onInit();

    currentUser.bindStream(_authService.authStateChanges);
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      clearBackendUser();

      await _authService.signInWithEmail(
        email: email,
        password: password,
      );

      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage.value = _getAuthError(e.code);
      return false;
    } catch (_) {
      errorMessage.value = 'Something went wrong. Please try again.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> register({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      await _authService.createAccount(
        email: email,
        password: password,
      );

      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage.value = _getAuthError(e.code);
      return false;
    } catch (_) {
      errorMessage.value = 'Something went wrong. Please try again.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> forgotPassword({
    required String email,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      await _authService.sendPasswordResetEmail(
        email: email.trim(),
      );

      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage.value = _getAuthError(e.code);
      return false;
    } catch (_) {
      errorMessage.value = 'Unable to send reset email. Please try again.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> verifyBackendUser() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await _authRepository.getCurrentUser();

      backendUser.value = response.user;
      subscriptionAccess.value = response.subscriptionAccess;
      isBackendVerified.value = true;

      return true;
    } catch (e) {
      clearBackendUser();

      errorMessage.value = e.toString().replaceFirst(
            'Exception: ',
            '',
          );

      return false;
    } finally {
      isLoading.value = false;
    }
  }

  void clearBackendUser() {
    backendUser.value = null;
    subscriptionAccess.value = null;
    isBackendVerified.value = false;
  }

  Future<void> logout() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      clearBackendUser();

      await _authService.signOut();
    } catch (_) {
      errorMessage.value = 'Unable to logout. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<String?> getIdToken() async {
    return _authService.getIdToken();
  }

  String _getAuthError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'weak-password':
        return 'Password must be stronger.';
      case 'network-request-failed':
        return 'Please check your internet connection.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}

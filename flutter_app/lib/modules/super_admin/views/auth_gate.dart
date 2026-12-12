import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/auth/controllers/auth_controller.dart';
import 'package:ramyaedu_app/modules/auth/views/login_screen.dart';
import 'package:ramyaedu_app/layouts/views/school_admin_layout.dart';
import 'package:ramyaedu_app/modules/super_admin/bindings/super_admin_dashboard_binding.dart';
import 'package:ramyaedu_app/modules/super_admin/controllers/super_admin_dashboard_controller.dart';
import 'package:ramyaedu_app/modules/super_admin/views/super_admin_layout.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final AuthController _authController;

  String? _verifiedUid;
  Future<bool>? _verificationFuture;

  @override
  void initState() {
    super.initState();

    _authController = Get.put(
      AuthController(),
      permanent: true,
    );
  }

  Future<bool> _verifyUser(String uid) {
    if (_verifiedUid != uid) {
      _verifiedUid = uid;
      _verificationFuture = _authController.verifyBackendUser();
    }

    return _verificationFuture!;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingScreen();
        }

        final user = snapshot.data;

        if (user == null) {
          _verifiedUid = null;
          _verificationFuture = null;
          _authController.clearBackendUser();

          return const LoginScreen();
        }

        return FutureBuilder<bool>(
          future: _verifyUser(user.uid),
          builder: (context, verificationSnapshot) {
            if (verificationSnapshot.connectionState != ConnectionState.done) {
              return const _LoadingScreen();
            }

            if (verificationSnapshot.data != true) {
              return _AccessDeniedScreen(
                message: _authController.errorMessage.value,
                onLogout: _authController.logout,
              );
            }

            final role = _authController.backendUser.value?.role;

            switch (role) {
              case 'super_admin':
                if (!Get.isRegistered<SuperAdminDashboardController>()) {
                  SuperAdminDashboardBinding().dependencies();
                }

                return const SuperAdminLayout();

              case 'school_admin':
                return const SchoolAdminLayout();

              case 'teacher':
              case 'student':
              case 'parent':
              case 'non_teaching_staff':
                if (kIsWeb) {
                  return _AccessDeniedScreen(
                    message: 'This role can access RamyaEdu through the '
                        'mobile application only.',
                    onLogout: _authController.logout,
                  );
                }

                return _AccessDeniedScreen(
                  message: 'Your mobile dashboard is under development.',
                  onLogout: _authController.logout,
                );

              default:
                return _AccessDeniedScreen(
                  message: 'Your account role is not authorized.',
                  onLogout: _authController.logout,
                );
            }
          },
        );
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class _AccessDeniedScreen extends StatelessWidget {
  final String message;
  final Future<void> Function() onLogout;

  const _AccessDeniedScreen({
    required this.message,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.lock_outline,
                size: 48,
                color: Colors.red,
              ),
              const SizedBox(height: 16),
              const Text(
                'Access Restricted',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message.isEmpty ? 'Unable to verify your account.' : message,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: () async {
                  await onLogout();
                },
                child: const Text('Logout'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

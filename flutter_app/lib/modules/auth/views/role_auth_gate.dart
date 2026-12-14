import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/layouts/views/school_admin_layout.dart';
import 'package:ramyaedu_app/modules/auth/controllers/auth_controller.dart';
import 'package:ramyaedu_app/modules/auth/views/login_screen.dart';
import 'package:ramyaedu_app/modules/parent_panel/views/parent_layout.dart';
import 'package:ramyaedu_app/modules/staff_panel/views/staff_layout.dart';
import 'package:ramyaedu_app/modules/student_panel/views/student_layout.dart';
import 'package:ramyaedu_app/modules/super_admin/bindings/super_admin_dashboard_binding.dart';
import 'package:ramyaedu_app/modules/super_admin/controllers/super_admin_layout_controller.dart';
import 'package:ramyaedu_app/modules/super_admin/views/super_admin_layout.dart';
import 'package:ramyaedu_app/modules/teacher_panel/views/teacher_layout.dart';

class RoleAuthGate extends StatefulWidget {
  const RoleAuthGate({super.key});

  @override
  State<RoleAuthGate> createState() => _RoleAuthGateState();
}

class _RoleAuthGateState extends State<RoleAuthGate> {
  late final AuthController _authController;
  Worker? _userWorker;
  String? _lastVerifiedUid;

  @override
  void initState() {
    super.initState();
    _authController = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : Get.put(AuthController());

    _verifyIfNeeded(_authController.currentUser.value);
    _userWorker = ever<User?>(_authController.currentUser, _verifyIfNeeded);
  }

  void _verifyIfNeeded(User? user) {
    if (user == null) {
      _lastVerifiedUid = null;
      return;
    }
    if (_lastVerifiedUid == user.uid && _authController.isBackendVerified.value) {
      return;
    }
    _lastVerifiedUid = user.uid;
    Future.microtask(() {
      if (mounted && _authController.currentUser.value?.uid == user.uid) {
        _authController.verifyBackendUser();
      }
    });
  }

  @override
  void dispose() {
    _userWorker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final user = _authController.currentUser.value;
      if (user == null) {
        return const LoginScreen();
      }

      if (_authController.isLoading.value &&
          !_authController.isBackendVerified.value) {
        return const Scaffold(
          backgroundColor: AppTheme.background,
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Verifying account with RamyaEdu server...'),
              ],
            ),
          ),
        );
      }

      final backendUser = _authController.backendUser.value;
      if (!_authController.isBackendVerified.value || backendUser == null) {
        return Scaffold(
          backgroundColor: AppTheme.background,
          body: Center(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.lock_outline, size: 46, color: Colors.red),
                    const SizedBox(height: 14),
                    const Text(
                      'Access Restricted',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _authController.errorMessage.value.isNotEmpty
                          ? _authController.errorMessage.value
                          : 'Unable to verify user with backend.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OutlinedButton(
                          onPressed: () => _authController.verifyBackendUser(),
                          child: const Text('Retry'),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: _authController.logout,
                          child: const Text('Logout'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }

      switch (backendUser.role) {
        case 'super_admin':
          if (!Get.isRegistered<SuperAdminLayoutController>()) {
            SuperAdminDashboardBinding().dependencies();
          }
          return const SuperAdminLayout();
        case 'school_admin':
          return const SchoolAdminLayout();
        case 'teacher':
          return const TeacherLayout();
        case 'student':
          return const StudentLayout();
        case 'parent':
          return const ParentLayout();
        case 'non_teaching_staff':
          return const StaffLayout();
        default:
          return Scaffold(
            backgroundColor: AppTheme.background,
            body: Center(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.lock_person_outlined,
                        size: 46,
                        color: Colors.orange,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Portal not enabled for role "${backendUser.role}" yet.',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _authController.logout,
                        child: const Text('Logout'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
      }
    });
  }
}

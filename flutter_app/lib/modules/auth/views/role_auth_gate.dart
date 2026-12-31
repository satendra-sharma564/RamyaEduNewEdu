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
        return Scaffold(
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(gradient: AppTheme.auroraGradient),
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 380),
                margin: const EdgeInsets.all(24),
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 32,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withOpacity(0.20)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryActionGradient,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.sky.withOpacity(0.45),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.school_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'RamyaEdu',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.6,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Verifying account with RamyaEdu server...',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }

      final backendUser = _authController.backendUser.value;
      if (!_authController.isBackendVerified.value || backendUser == null) {
        return Scaffold(
          backgroundColor: AppTheme.background,
          body: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 420),
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.all(32),
              decoration: AppTheme.elevatedCardDecoration,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppTheme.danger.withOpacity(0.10),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.lock_outline_rounded,
                      size: 30,
                      color: AppTheme.danger,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _authController.errorMessage.value
                            .toLowerCase()
                            .contains('subscription') ||
                        _authController.errorMessage.value
                            .toLowerCase()
                            .contains('suspended')
                        ? 'Portal Suspended'
                        : 'Access Restricted',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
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
                  const SizedBox(height: 22),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _authController.verifyBackendUser(),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Retry'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: _authController.logout,
                        icon: const Icon(Icons.logout_rounded, size: 18),
                        label: const Text('Logout'),
                      ),
                    ],
                  ),
                ],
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

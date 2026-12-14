import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/modules/auth/controllers/auth_controller.dart';
import 'package:ramyaedu_app/modules/school_admin/controllers/school_profile_controller.dart';
import 'package:ramyaedu_app/modules/school_admin/controllers/school_branding_controller.dart';
import 'package:ramyaedu_app/modules/school_admin/models/school_profile_model.dart';

import 'package:ramyaedu_app/modules/school_admin/views/widgets/profile_card_widget.dart';
import 'package:ramyaedu_app/modules/school_admin/views/widgets/profile_header_widget.dart';
import 'package:ramyaedu_app/modules/school_admin/views/widgets/school_details_widget.dart';
import 'package:ramyaedu_app/modules/school_admin/views/widgets/account_information_widget.dart';
import 'package:ramyaedu_app/modules/school_admin/views/widgets/account_security_widget.dart';
import 'package:ramyaedu_app/modules/school_admin/views/widgets/school_branding_section.dart';

class SchoolAdminProfilePage extends StatelessWidget {
  const SchoolAdminProfilePage({super.key});

  Future<void> _confirmLogout(
    BuildContext context,
    AuthController controller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout Confirmation'),
        content: const Text(
          'Are you sure you want to logout from RamyaEdu?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(dialogContext, true),
            icon: const Icon(Icons.logout, size: 18),
            label: const Text('Logout'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await controller.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    final schoolController = Get.isRegistered<SchoolProfileController>()
        ? Get.find<SchoolProfileController>()
        : Get.put(SchoolProfileController());

    final brandingController = Get.isRegistered<SchoolBrandingController>()
        ? Get.find<SchoolBrandingController>()
        : Get.put(SchoolBrandingController());

    return Obx(() {
      final firebaseUser = authController.currentUser.value;
      final backendUser = authController.backendUser.value;

      final name = firebaseUser?.displayName?.trim().isNotEmpty == true
          ? firebaseUser!.displayName!
          : 'School Admin';

      final email =
          backendUser?.email ?? firebaseUser?.email ?? 'Not available';

      final role = backendUser?.role ?? 'school_admin';

      final userId = backendUser?.uid ?? firebaseUser?.uid ?? 'Not available';

      return SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'My Profile',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Manage your school administrator account.',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 24),
                ProfileHeaderWidget(
                  name: name,
                  email: email,
                ),
                const SizedBox(height: 22),
                _buildSchoolDetails(schoolController),
                const SizedBox(height: 22),
                SchoolBrandingSection(
                  controller: brandingController,
                ),
                const SizedBox(height: 22),
                AccountInformationWidget(
                  name: name,
                  email: email,
                  role: role,
                  userId: userId,
                  emailVerified: firebaseUser?.emailVerified == true,
                ),
                const SizedBox(height: 22),
                Obx(
                  () => AccountSecurityWidget(
                    isLoading: authController.isLoading.value,
                    onLogout: () => _confirmLogout(
                      context,
                      authController,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildSchoolDetails(
    SchoolProfileController controller,
  ) {
    return Obx(() {
      final SchoolProfileModel? school = controller.school.value;

      if (controller.isLoading.value && school == null) {
        return const ProfileCardWidget(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child: CircularProgressIndicator(),
            ),
          ),
        );
      }

      if (controller.errorMessage.value.isNotEmpty && school == null) {
        return ProfileCardWidget(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'School Details',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                controller.errorMessage.value,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: controller.fetchSchoolProfile,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        );
      }

      if (school == null) {
        return const SizedBox.shrink();
      }

      return SchoolDetailsWidget(school: school);
    });
  }
}

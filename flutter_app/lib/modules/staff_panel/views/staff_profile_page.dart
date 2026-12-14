import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/modules/auth/controllers/auth_controller.dart';
import '../controllers/staff_portal_controllers.dart';

class StaffProfilePage extends StatelessWidget {
  const StaffProfilePage({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    if (!Get.isRegistered<AuthController>()) return;
    final authCtrl = Get.find<AuthController>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout Confirmation'),
        content: const Text('Are you sure you want to logout from RamyaEdu?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.logout, size: 18),
            label: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await authCtrl.logout();
    }
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return ListTile(
      dense: true,
      leading: Icon(icon, color: AppTheme.primary),
      title: Text(
        label,
        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
      ),
      subtitle: Text(
        value.isEmpty ? 'Not specified' : value,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppTheme.textPrimary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dashCtrl = Get.isRegistered<StaffPortalDashboardController>()
        ? Get.find<StaffPortalDashboardController>()
        : Get.put(StaffPortalDashboardController());
    final authCtrl = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Obx(() {
            final d = dashCtrl.dashboard.value;
            final p = d.profile;
            final displayName = p.name.isNotEmpty
                ? p.name
                : (authCtrl?.currentUser.value?.displayName ?? 'Staff Member');
            final email = p.email.isNotEmpty
                ? p.email
                : (authCtrl?.currentUser.value?.email ?? 'Not available');

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'My Profile',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'View your non-teaching staff account, department, and school.',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 14,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: AppTheme.primary,
                              child: Text(
                                displayName[0].toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  displayName,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  email,
                                  style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () => _confirmLogout(context),
                          icon: const Icon(Icons.logout, size: 18),
                          label: const Text('Logout'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Column(
                    children: [
                      _infoRow(Icons.school_outlined, 'School', d.schoolName),
                      const Divider(height: 1),
                      _infoRow(
                        Icons.badge_outlined,
                        'Employee ID',
                        p.employeeId,
                      ),
                      const Divider(height: 1),
                      _infoRow(
                        Icons.work_outline,
                        'Role / Category',
                        p.roleCategory,
                      ),
                      const Divider(height: 1),
                      _infoRow(
                        Icons.apartment_outlined,
                        'Department',
                        p.subjectOrDepartment,
                      ),
                      const Divider(height: 1),
                      _infoRow(Icons.phone_outlined, 'Phone', p.phone),
                    ],
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

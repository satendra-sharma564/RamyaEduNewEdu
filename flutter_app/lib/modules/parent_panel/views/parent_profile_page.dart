import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/modules/auth/controllers/auth_controller.dart';
import '../controllers/parent_portal_controllers.dart';

class ParentProfilePage extends StatelessWidget {
  const ParentProfilePage({super.key});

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
    final dashCtrl = Get.isRegistered<ParentPortalDashboardController>()
        ? Get.find<ParentPortalDashboardController>()
        : Get.put(ParentPortalDashboardController());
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
            final displayName = d.parentName.isNotEmpty
                ? d.parentName
                : (authCtrl?.currentUser.value?.displayName ?? 'Parent');
            final email = d.parentEmail.isNotEmpty
                ? d.parentEmail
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
                  'View your parent portal account, linked children, and school.',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 20),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 38,
                          backgroundColor: AppTheme.primary,
                          child: Text(
                            displayName.isNotEmpty
                                ? displayName[0].toUpperCase()
                                : 'P',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          displayName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          email,
                          style: const TextStyle(color: AppTheme.textSecondary),
                        ),
                        const SizedBox(height: 10),
                        Chip(
                          label: const Text('PARENT'),
                          backgroundColor: AppTheme.primary.withOpacity(0.10),
                          labelStyle: const TextStyle(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Divider(),
                        _infoRow(
                          Icons.apartment_outlined,
                          'School Name',
                          d.schoolName,
                        ),
                        _infoRow(
                          Icons.qr_code_outlined,
                          'School Code',
                          d.schoolCode,
                        ),
                        _infoRow(
                          Icons.child_care_outlined,
                          'Linked Children',
                          d.children.isEmpty
                              ? 'None linked'
                              : d.children
                                  .map((c) =>
                                      '${c.name} (${c.className}-${c.section})')
                                  .join(', '),
                        ),
                        const SizedBox(height: 16),
                        if (authCtrl != null)
                          Align(
                            alignment: Alignment.centerRight,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () => _confirmLogout(context),
                              icon: const Icon(Icons.logout, size: 18),
                              label: const Text('Logout'),
                            ),
                          ),
                      ],
                    ),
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

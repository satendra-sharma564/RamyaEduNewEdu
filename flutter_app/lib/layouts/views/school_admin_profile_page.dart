// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// import '../../core/theme/app_theme.dart';
// import '../../modules/auth/controllers/auth_controller.dart';

// class SchoolAdminProfilePage extends StatelessWidget {
//   const SchoolAdminProfilePage({super.key});

//   Future<void> _confirmLogout(
//     BuildContext context,
//     AuthController controller,
//   ) async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (dialogContext) => AlertDialog(
//         title: const Text('Logout Confirmation'),
//         content: const Text(
//           'Are you sure you want to logout from RamyaEdu?',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(dialogContext, false),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton.icon(
//             onPressed: () => Navigator.pop(dialogContext, true),
//             icon: const Icon(Icons.logout, size: 18),
//             label: const Text('Logout'),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red,
//               foregroundColor: Colors.white,
//             ),
//           ),
//         ],
//       ),
//     );

//     if (confirmed == true) {
//       await controller.logout();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final controller = Get.find<AuthController>();

//     return Obx(() {
//       final firebaseUser = controller.currentUser.value;
//       final backendUser = controller.backendUser.value;

//       final name = firebaseUser?.displayName?.trim().isNotEmpty == true
//           ? firebaseUser!.displayName!
//           : 'School Admin';

//       final email =
//           backendUser?.email ?? firebaseUser?.email ?? 'Not available';

//       final role = backendUser?.role ?? 'school_admin';

//       return SingleChildScrollView(
//         padding: const EdgeInsets.all(24),
//         child: Center(
//           child: ConstrainedBox(
//             constraints: const BoxConstraints(maxWidth: 850),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   'My Profile',
//                   style: TextStyle(
//                     fontSize: 24,
//                     fontWeight: FontWeight.bold,
//                     color: AppTheme.textPrimary,
//                   ),
//                 ),
//                 const SizedBox(height: 6),
//                 const Text(
//                   'Manage your school administrator account.',
//                   style: TextStyle(
//                     color: AppTheme.textSecondary,
//                     fontSize: 13,
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//                 _ProfileCard(
//                   child: Column(
//                     children: [
//                       CircleAvatar(
//                         radius: 42,
//                         backgroundColor: AppTheme.primary,
//                         child: Text(
//                           name.isNotEmpty ? name[0].toUpperCase() : 'S',
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 32,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 14),
//                       Text(
//                         name,
//                         style: const TextStyle(
//                           fontSize: 21,
//                           fontWeight: FontWeight.bold,
//                           color: AppTheme.textPrimary,
//                         ),
//                       ),
//                       const SizedBox(height: 5),
//                       Text(
//                         email,
//                         style: const TextStyle(
//                           color: AppTheme.textSecondary,
//                           fontSize: 13,
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 14,
//                           vertical: 7,
//                         ),
//                         decoration: BoxDecoration(
//                           color: AppTheme.accent.withOpacity(0.10),
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: const Text(
//                           'SCHOOL ADMIN',
//                           style: TextStyle(
//                             color: AppTheme.accent,
//                             fontWeight: FontWeight.bold,
//                             fontSize: 11,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 22),
//                 _ProfileCard(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         'Account Information',
//                         style: TextStyle(
//                           fontSize: 17,
//                           fontWeight: FontWeight.bold,
//                           color: AppTheme.textPrimary,
//                         ),
//                       ),
//                       const SizedBox(height: 20),
//                       _ProfileInfoRow(
//                         icon: Icons.person_outline,
//                         label: 'Account Name',
//                         value: name,
//                       ),
//                       const Divider(height: 28),
//                       _ProfileInfoRow(
//                         icon: Icons.email_outlined,
//                         label: 'Email Address',
//                         value: email,
//                       ),
//                       const Divider(height: 28),
//                       _ProfileInfoRow(
//                         icon: Icons.verified_user_outlined,
//                         label: 'Email Verification',
//                         value: firebaseUser?.emailVerified == true
//                             ? 'Verified'
//                             : 'Not Verified',
//                         valueColor: firebaseUser?.emailVerified == true
//                             ? Colors.green
//                             : Colors.orange,
//                       ),
//                       const Divider(height: 28),
//                       _ProfileInfoRow(
//                         icon: Icons.admin_panel_settings_outlined,
//                         label: 'Account Role',
//                         value: role.replaceAll('_', ' ').toUpperCase(),
//                       ),
//                       const Divider(height: 28),
//                       _ProfileInfoRow(
//                         icon: Icons.fingerprint,
//                         label: 'User ID',
//                         value: backendUser?.uid ??
//                             firebaseUser?.uid ??
//                             'Not available',
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 22),
//                 _ProfileCard(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         'Account Security',
//                         style: TextStyle(
//                           fontSize: 17,
//                           fontWeight: FontWeight.bold,
//                           color: AppTheme.textPrimary,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       const Text(
//                         'Sign out securely from your School Admin account.',
//                         style: TextStyle(
//                           fontSize: 13,
//                           color: AppTheme.textSecondary,
//                         ),
//                       ),
//                       const SizedBox(height: 20),
//                       SizedBox(
//                         width: double.infinity,
//                         child: OutlinedButton.icon(
//                           onPressed: controller.isLoading.value
//                               ? null
//                               : () => _confirmLogout(
//                                     context,
//                                     controller,
//                                   ),
//                           icon: const Icon(Icons.logout_rounded),
//                           label: const Text('Logout'),
//                           style: OutlinedButton.styleFrom(
//                             foregroundColor: Colors.red,
//                             side: const BorderSide(color: Colors.red),
//                             padding: const EdgeInsets.symmetric(
//                               vertical: 16,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       );
//     });
//   }
// }

// class _ProfileCard extends StatelessWidget {
//   final Widget child;

//   const _ProfileCard({required this.child});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         color: AppTheme.surface,
//         borderRadius: BorderRadius.circular(18),
//         border: Border.all(color: AppTheme.border),
//       ),
//       child: child,
//     );
//   }
// }

// class _ProfileInfoRow extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final String value;
//   final Color? valueColor;

//   const _ProfileInfoRow({
//     required this.icon,
//     required this.label,
//     required this.value,
//     this.valueColor,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Icon(icon, size: 21, color: AppTheme.accent),
//         const SizedBox(width: 14),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 label,
//                 style: const TextStyle(
//                   fontSize: 12,
//                   color: AppTheme.textSecondary,
//                 ),
//               ),
//               const SizedBox(height: 5),
//               SelectableText(
//                 value,
//                 style: TextStyle(
//                   fontSize: 13,
//                   fontWeight: FontWeight.w600,
//                   color: valueColor ?? AppTheme.textPrimary,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_theme.dart';
import '../../modules/auth/controllers/auth_controller.dart';
import '../../modules/school_admin/controllers/school_profile_controller.dart';
import '../../modules/school_admin/models/school_profile_model.dart';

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

    return Obx(() {
      final firebaseUser = authController.currentUser.value;
      final backendUser = authController.backendUser.value;

      final name = firebaseUser?.displayName?.trim().isNotEmpty == true
          ? firebaseUser!.displayName!
          : 'School Admin';

      final email =
          backendUser?.email ?? firebaseUser?.email ?? 'Not available';

      final role = backendUser?.role ?? 'school_admin';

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

                // Profile Header
                _ProfileCard(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 42,
                        backgroundColor: AppTheme.primary,
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : 'S',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        email,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.accent.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'SCHOOL ADMIN',
                          style: TextStyle(
                            color: AppTheme.accent,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // School Details
                Obx(() {
                  final school = schoolController.school.value;

                  if (schoolController.isLoading.value && school == null) {
                    return const _ProfileCard(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    );
                  }

                  if (schoolController.errorMessage.value.isNotEmpty &&
                      school == null) {
                    return _ProfileCard(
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
                            schoolController.errorMessage.value,
                            style: const TextStyle(color: Colors.red),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: schoolController.fetchSchoolProfile,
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

                  return _SchoolDetailsCard(school: school);
                }),

                const SizedBox(height: 22),

                // Account Information
                _ProfileCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Account Information',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      _ProfileInfoRow(
                        icon: Icons.person_outline,
                        label: 'Account Name',
                        value: name,
                      ),
                      const Divider(height: 28),
                      _ProfileInfoRow(
                        icon: Icons.email_outlined,
                        label: 'Email Address',
                        value: email,
                      ),
                      const Divider(height: 28),
                      _ProfileInfoRow(
                        icon: Icons.verified_user_outlined,
                        label: 'Email Verification',
                        value: firebaseUser?.emailVerified == true
                            ? 'Verified'
                            : 'Not Verified',
                        valueColor: firebaseUser?.emailVerified == true
                            ? Colors.green
                            : Colors.orange,
                      ),
                      const Divider(height: 28),
                      _ProfileInfoRow(
                        icon: Icons.admin_panel_settings_outlined,
                        label: 'Account Role',
                        value: role.replaceAll('_', ' ').toUpperCase(),
                      ),
                      const Divider(height: 28),
                      _ProfileInfoRow(
                        icon: Icons.fingerprint,
                        label: 'User ID',
                        value: backendUser?.uid ??
                            firebaseUser?.uid ??
                            'Not available',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // Account Security
                _ProfileCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Account Security',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Sign out securely from your School Admin account.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: authController.isLoading.value
                              ? null
                              : () => _confirmLogout(
                                    context,
                                    authController,
                                  ),
                          icon: const Icon(Icons.logout_rounded),
                          label: const Text('Logout'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                            padding: const EdgeInsets.symmetric(
                              vertical: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _SchoolDetailsCard extends StatelessWidget {
  final SchoolProfileModel school;

  const _SchoolDetailsCard({required this.school});

  @override
  Widget build(BuildContext context) {
    return _ProfileCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.school_outlined,
                color: AppTheme.accent,
                size: 23,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'School Details',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          _ProfileInfoRow(
            icon: Icons.business_outlined,
            label: 'School Name',
            value: school.schoolName,
          ),
          const Divider(height: 28),
          _ProfileInfoRow(
            icon: Icons.tag,
            label: 'School Code',
            value: school.schoolCode,
          ),
          const Divider(height: 28),
          _ProfileInfoRow(
            icon: Icons.email_outlined,
            label: 'School Email',
            value: school.email,
          ),
          const Divider(height: 28),
          _ProfileInfoRow(
            icon: Icons.phone_outlined,
            label: 'School Phone',
            value: school.phone,
          ),
          const Divider(height: 28),
          _ProfileInfoRow(
            icon: Icons.location_on_outlined,
            label: 'School Address',
            value: school.address,
          ),
          const Divider(height: 28),
          _ProfileInfoRow(
            icon: Icons.person_outline,
            label: 'Principal Name',
            value: school.principalName,
          ),
          const Divider(height: 28),
          _ProfileInfoRow(
            icon: Icons.language_outlined,
            label: 'Website',
            value: school.website,
          ),
          const Divider(height: 28),
          _ProfileInfoRow(
            icon: Icons.admin_panel_settings_outlined,
            label: 'Admin Name',
            value: school.adminName,
          ),
          const Divider(height: 28),
          _ProfileInfoRow(
            icon: Icons.alternate_email,
            label: 'Admin Email',
            value: school.adminEmail,
          ),
          const Divider(height: 28),
          _ProfileInfoRow(
            icon: Icons.phone_android_outlined,
            label: 'Admin Phone',
            value: school.adminPhone,
          ),
          const Divider(height: 28),
          _ProfileInfoRow(
            icon: Icons.verified_outlined,
            label: 'School Status',
            value: school.status.toUpperCase(),
            valueColor: school.status.toLowerCase() == 'active'
                ? Colors.green
                : Colors.orange,
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final Widget child;

  const _ProfileCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: child,
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 21, color: AppTheme.accent),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 5),
              SelectableText(
                value.isEmpty ? 'Not available' : value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/staff_layout_controller.dart';
import '../controllers/staff_portal_controllers.dart';

class StaffDashboardHome extends StatelessWidget {
  const StaffDashboardHome({super.key});

  Widget _statCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppTheme.textSecondary,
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
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<StaffPortalDashboardController>()
        ? Get.find<StaffPortalDashboardController>()
        : Get.put(StaffPortalDashboardController());
    final layout = Get.isRegistered<StaffLayoutController>()
        ? Get.find<StaffLayoutController>()
        : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 1000
              ? 4
              : constraints.maxWidth >= 600
                  ? 2
                  : 1;

          return Obx(() {
            final d = controller.dashboard.value;
            final profile = d.profile;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ErpPageHeader(
                  title: profile.name.isNotEmpty
                      ? 'Welcome, ${profile.name}'
                      : 'Staff Operations Overview',
                  subtitle: d.schoolName.isNotEmpty
                      ? '${d.schoolName} • ${profile.subjectOrDepartment.isNotEmpty ? profile.subjectOrDepartment : profile.roleCategory}'
                      : 'Manage daily transport, library, fee counter, and school notices.',
                  icon: Icons.badge_outlined,
                  onRefresh: controller.fetchDashboard,
                ),
                const SizedBox(height: 20),
                if (controller.errorMessage.value.isNotEmpty)
                  ErpErrorBanner(
                    message: controller.errorMessage.value,
                    onRetry: controller.fetchDashboard,
                  ),
                if (controller.isLoading.value && d.schoolName.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else ...[
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: columns,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: columns == 1 ? 2.8 : 2.1,
                    children: [
                      _statCard(
                        title: 'Active Bus Routes',
                        value: '${d.activeRoutes}/${d.totalRoutes}',
                        subtitle: '${d.maintenanceRoutes} in maintenance',
                        icon: Icons.directions_bus_outlined,
                        color: const Color(0xFF1D4ED8),
                        onTap: () => layout?.selectMenu(1),
                      ),
                      _statCard(
                        title: 'Library Available',
                        value: '${d.availableBookCopies}/${d.totalBookCopies}',
                        subtitle: '${d.totalBookTitles} titles cataloged',
                        icon: Icons.local_library_outlined,
                        color: const Color(0xFF047857),
                        onTap: () => layout?.selectMenu(2),
                      ),
                      _statCard(
                        title: 'Pending Fee Invoices',
                        value: '${d.pendingInvoices}',
                        subtitle:
                            '₹${d.pendingFeeBalance.toStringAsFixed(0)} balance due',
                        icon: Icons.payments_outlined,
                        color: const Color(0xFFD97706),
                        onTap: () => layout?.selectMenu(3),
                      ),
                      _statCard(
                        title: 'Campus Staff',
                        value: '${d.totalStaffCount}',
                        subtitle: '${d.noticesCount} active staff notices',
                        icon: Icons.groups_outlined,
                        color: const Color(0xFF6D28D9),
                        onTap: () => layout?.selectMenu(4),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Expanded(
                                child: Text(
                                  'Recent Notices for Staff',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              TextButton(
                                onPressed: () => layout?.selectMenu(4),
                                child: const Text('View All & Directory'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (d.recentNotices.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: Center(
                                child: Text(
                                  'No recent notices for staff.',
                                  style:
                                      TextStyle(color: AppTheme.textSecondary),
                                ),
                              ),
                            )
                          else
                            ...d.recentNotices.map(
                              (n) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: CircleAvatar(
                                  backgroundColor:
                                      AppTheme.primary.withOpacity(0.1),
                                  child: const Icon(
                                    Icons.campaign_outlined,
                                    color: AppTheme.primary,
                                    size: 18,
                                  ),
                                ),
                                title: Text(
                                  n.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                subtitle: Text(
                                  n.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: ErpStatusPill(
                                  label: n.priority,
                                  color: n.priority == 'Urgent'
                                      ? Colors.red
                                      : n.priority == 'Important'
                                          ? Colors.orange
                                          : AppTheme.primary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            );
          });
        },
      ),
    );
  }
}

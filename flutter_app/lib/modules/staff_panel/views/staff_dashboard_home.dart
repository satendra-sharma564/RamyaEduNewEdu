import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import 'package:ramyaedu_app/shared/widgets/premium_ui_widgets.dart';
import '../controllers/staff_layout_controller.dart';
import '../controllers/staff_portal_controllers.dart';

class StaffDashboardHome extends StatelessWidget {
  const StaffDashboardHome({super.key});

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
                PremiumHeroBanner(
                  badge: 'CAMPUS OPERATIONS DESK',
                  title: profile.name.isNotEmpty
                      ? 'Welcome, ${profile.name}'
                      : 'Staff Operations Overview',
                  subtitle: d.schoolName.isNotEmpty
                      ? '${d.schoolName} • ${profile.subjectOrDepartment.isNotEmpty ? profile.subjectOrDepartment : profile.roleCategory}'
                      : 'Manage daily transport, library, fee counter, and school notices.',
                  icon: Icons.badge_rounded,
                  gradientColors: const [
                    Color(0xFF0F172A),
                    Color(0xFF4C1D95),
                    Color(0xFF7C3AED),
                  ],
                  onRefresh: controller.fetchDashboard,
                  primaryActionLabel: layout == null ? null : 'Fee Counter',
                  primaryActionIcon: Icons.payments_rounded,
                  onPrimaryAction:
                      layout == null ? null : () => layout.selectMenu(3),
                  highlights: [
                    ('Active Bus Routes', '${d.activeRoutes}/${d.totalRoutes}'),
                    ('Campus Staff', '${d.totalStaffCount}'),
                  ],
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
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 4,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      mainAxisExtent: 120,
                    ),
                    itemBuilder: (_, idx) {
                      return switch (idx) {
                        0 => PremiumStatCard(
                            title: 'Active Bus Routes',
                            value: '${d.activeRoutes}/${d.totalRoutes}',
                            subtitle: '${d.maintenanceRoutes} in maintenance',
                            icon: Icons.directions_bus_rounded,
                            color: AppTheme.accent,
                            onTap: () => layout?.selectMenu(1),
                          ),
                        1 => PremiumStatCard(
                            title: 'Library Available',
                            value:
                                '${d.availableBookCopies}/${d.totalBookCopies}',
                            subtitle: '${d.totalBookTitles} titles cataloged',
                            icon: Icons.local_library_rounded,
                            color: AppTheme.success,
                            onTap: () => layout?.selectMenu(2),
                          ),
                        2 => PremiumStatCard(
                            title: 'Pending Fee Invoices',
                            value: '${d.pendingInvoices}',
                            subtitle:
                                '₹${d.pendingFeeBalance.toStringAsFixed(0)} balance due',
                            icon: Icons.payments_rounded,
                            color: AppTheme.warning,
                            onTap: () => layout?.selectMenu(3),
                          ),
                        _ => PremiumStatCard(
                            title: 'Campus Staff',
                            value: '${d.totalStaffCount}',
                            subtitle: '${d.noticesCount} active staff notices',
                            icon: Icons.groups_rounded,
                            color: AppTheme.violet,
                            onTap: () => layout?.selectMenu(4),
                          ),
                      };
                    },
                  ),
                  const SizedBox(height: 22),
                  PremiumSectionCard(
                    title: 'Recent Notices for Staff',
                    subtitle: 'Latest operational circulars & updates',
                    icon: Icons.campaign_rounded,
                    accentColor: AppTheme.violet,
                    trailing: TextButton.icon(
                      onPressed: () => layout?.selectMenu(4),
                      icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                      label: const Text('View All & Directory'),
                    ),
                    child: d.recentNotices.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: Text(
                                'No recent notices for staff.',
                                style:
                                    TextStyle(color: AppTheme.textSecondary),
                              ),
                            ),
                          )
                        : Column(
                            children: d.recentNotices.map((n) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppTheme.surfaceMuted,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppTheme.border),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color:
                                            AppTheme.violet.withOpacity(0.11),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(
                                        Icons.campaign_rounded,
                                        color: AppTheme.violet,
                                        size: 19,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            n.title,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13.5,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            n.description,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppTheme.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    ErpStatusPill(
                                      label: n.priority,
                                      color: n.priority == 'Urgent'
                                          ? AppTheme.danger
                                          : n.priority == 'Important'
                                              ? AppTheme.warning
                                              : AppTheme.indigo,
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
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

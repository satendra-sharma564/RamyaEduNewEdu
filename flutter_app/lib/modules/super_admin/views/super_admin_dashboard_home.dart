import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/super_admin_dashboard_controller.dart';
import '../controllers/super_admin_layout_controller.dart';
import 'widgets/super_admin_stat_card.dart';

class SuperAdminDashboardHome extends StatelessWidget {
  const SuperAdminDashboardHome({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<SuperAdminDashboardController>()
        ? Get.find<SuperAdminDashboardController>()
        : Get.put(SuperAdminDashboardController());

    return Container(
      color: AppTheme.background,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 1100
              ? 4
              : constraints.maxWidth >= 650
                  ? 2
                  : 1;
          final wide = constraints.maxWidth >= 820;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Super Admin Dashboard',
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Live platform metrics across registered schools, subscriptions, licenses, payments & support.',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Refresh Platform Overview',
                      onPressed: controller.fetchDashboard,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Obx(() {
                  if (controller.errorMessage.value.isNotEmpty) {
                    return ErpErrorBanner(
                      message: controller.errorMessage.value,
                      onRetry: controller.fetchDashboard,
                    );
                  }
                  return const SizedBox.shrink();
                }),
                Obx(() {
                  final stats = controller.stats;
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: stats.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      mainAxisExtent: 135,
                    ),
                    itemBuilder: (context, index) {
                      return SuperAdminStatCard(stat: stats[index]);
                    },
                  );
                }),
                const SizedBox(height: 24),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _QuickNavigationCard()),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _RecentPlatformActivities(controller: controller),
                      ),
                    ],
                  )
                else ...[
                  _QuickNavigationCard(),
                  const SizedBox(height: 16),
                  _RecentPlatformActivities(controller: controller),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _QuickNavigationCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final layout = Get.isRegistered<SuperAdminLayoutController>()
        ? Get.find<SuperAdminLayoutController>()
        : null;

    final links = <(int, String, IconData)>[
      (1, 'Schools Directory', Icons.apartment_outlined),
      (2, 'Subscriptions', Icons.subscriptions_outlined),
      (3, 'License Keys', Icons.verified_user_outlined),
      (4, 'Payments', Icons.payments_outlined),
      (5, 'Analytics', Icons.analytics_outlined),
      (6, 'Support Tickets', Icons.support_agent_outlined),
      (7, 'Platform Settings', Icons.settings_outlined),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.admin_panel_settings_outlined,
                  color: AppTheme.primary,
                ),
                SizedBox(width: 10),
                Text(
                  'Platform Quick Actions',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Manage central licensing, school accounts, billing records, and support tickets.',
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: links
                  .map(
                    (entry) => ActionChip(
                      avatar: Icon(entry.$3, size: 16, color: AppTheme.primary),
                      label: Text(entry.$2),
                      onPressed: layout == null
                          ? null
                          : () => layout.selectMenu(entry.$1),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentPlatformActivities extends StatelessWidget {
  final SuperAdminDashboardController controller;

  const _RecentPlatformActivities({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recent Platform Activity',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Obx(() {
              if (controller.isLoading.value &&
                  controller.recentActivities.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (controller.recentActivities.isEmpty) {
                return const Text(
                  'No school registrations, payments, or support activity recorded yet.',
                  style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                );
              }
              return Column(
                children: controller.recentActivities.map((act) {
                  final dateLabel = (act.timestamp ?? '').length >= 10
                      ? act.timestamp!.substring(0, 10)
                      : '';
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: ErpStatusPill(
                      label: act.category,
                      color: AppTheme.primary,
                    ),
                    title: Text(
                      act.title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: dateLabel.isNotEmpty
                        ? Text(
                            dateLabel,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
                          )
                        : null,
                  );
                }).toList(),
              );
            }),
          ],
        ),
      ),
    );
  }
}

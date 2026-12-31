import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import 'package:ramyaedu_app/shared/widgets/premium_ui_widgets.dart';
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
    final layout = Get.isRegistered<SuperAdminLayoutController>()
        ? Get.find<SuperAdminLayoutController>()
        : null;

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
                PremiumHeroBanner(
                  badge: 'CENTRAL PLATFORM CONSOLE',
                  title: 'Super Admin Dashboard',
                  subtitle:
                      'Live platform metrics across registered schools, subscriptions, licenses, payments & support.',
                  icon: Icons.admin_panel_settings_rounded,
                  gradientColors: const [
                    Color(0xFF0F172A),
                    Color(0xFF31105E),
                    Color(0xFF4F46E5),
                  ],
                  onRefresh: controller.fetchDashboard,
                  primaryActionLabel: layout == null ? null : 'Schools Directory',
                  primaryActionIcon: Icons.apartment_rounded,
                  onPrimaryAction:
                      layout == null ? null : () => layout.selectMenu(1),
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
                      mainAxisExtent: 120,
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

    final links = <(int, String, IconData, Color)>[
      (1, 'Schools Directory', Icons.apartment_rounded, AppTheme.indigo),
      (2, 'Subscriptions', Icons.subscriptions_rounded, AppTheme.violet),
      (3, 'License Keys', Icons.verified_user_rounded, AppTheme.success),
      (4, 'Payments', Icons.payments_rounded, AppTheme.warning),
      (5, 'Analytics', Icons.analytics_rounded, AppTheme.sky),
      (6, 'Support Tickets', Icons.support_agent_rounded, AppTheme.danger),
      (7, 'Platform Settings', Icons.settings_rounded, AppTheme.primary),
    ];

    return PremiumSectionCard(
      title: 'Platform Quick Actions',
      subtitle:
          'Manage central licensing, school accounts, billing & support tickets',
      icon: Icons.admin_panel_settings_rounded,
      accentColor: AppTheme.violet,
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: links
            .map(
              (entry) => PremiumQuickActionTile(
                icon: entry.$3,
                label: entry.$2,
                accentColor: entry.$4,
                onTap: layout == null ? null : () => layout.selectMenu(entry.$1),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _RecentPlatformActivities extends StatelessWidget {
  final SuperAdminDashboardController controller;

  const _RecentPlatformActivities({required this.controller});

  @override
  Widget build(BuildContext context) {
    return PremiumSectionCard(
      title: 'Recent Platform Activity',
      subtitle: 'Latest registrations, billing & license events',
      icon: Icons.timeline_rounded,
      accentColor: AppTheme.indigo,
      child: Obx(() {
        if (controller.isLoading.value &&
            controller.recentActivities.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(20),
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
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.surfaceMuted,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: Row(
                children: [
                  ErpStatusPill(
                    label: act.category,
                    color: AppTheme.indigo,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      act.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  if (dateLabel.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Text(
                      dateLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            );
          }).toList(),
        );
      }),
    );
  }
}

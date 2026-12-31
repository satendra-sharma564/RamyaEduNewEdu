import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/layouts/controllers/school_admin_layout_controller.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import 'package:ramyaedu_app/shared/widgets/premium_ui_widgets.dart';
import '../controllers/dashboard_controller.dart';
import 'widgets/attendance_overview.dart';
import 'widgets/dashboard_stat_card.dart';
import 'widgets/recent_activities.dart';

class DashboardHome extends StatelessWidget {
  const DashboardHome({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<DashboardController>()
        ? Get.find<DashboardController>()
        : Get.put(DashboardController());
    final layout = Get.isRegistered<SchoolAdminLayoutController>()
        ? Get.find<SchoolAdminLayoutController>()
        : null;

    return Container(
      color: AppTheme.background,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 1040
              ? 4
              : constraints.maxWidth >= 600
                  ? 2
                  : 1;
          final wide = constraints.maxWidth >= 820;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(() {
                  final pct = controller.attendancePercent.value;
                  final marked = controller.markedAttendanceToday.value;
                  return PremiumHeroBanner(
                    badge: 'SCHOOL COMMAND CENTER',
                    title: 'Dashboard Overview',
                    subtitle:
                        'Welcome back! Live metrics from Firestore across admissions, attendance, fees & operations.',
                    icon: Icons.auto_awesome_rounded,
                    gradientColors: const [
                      Color(0xFF0F172A),
                      Color(0xFF1E1B4B),
                      Color(0xFF2563EB),
                    ],
                    onRefresh: controller.fetchOverview,
                    primaryActionLabel: layout == null ? null : 'Students',
                    primaryActionIcon: Icons.school_rounded,
                    onPrimaryAction:
                        layout == null ? null : () => layout.selectMenu(1),
                    highlights: [
                      (
                        'Attendance Today',
                        marked > 0 ? '${pct.toStringAsFixed(1)}%' : 'Pending',
                      ),
                      (
                        'Recent Updates',
                        '${controller.recentActivities.length}',
                      ),
                    ],
                  );
                }),
                const SizedBox(height: 20),
                Obx(() {
                  if (controller.errorMessage.value.isNotEmpty) {
                    return ErpErrorBanner(
                      message: controller.errorMessage.value,
                      onRetry: controller.fetchOverview,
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
                      mainAxisExtent: 118,
                    ),
                    itemBuilder: (_, index) =>
                        DashboardStatCard(stat: stats[index]),
                  );
                }),
                if (layout != null) ...[
                  const SizedBox(height: 20),
                  PremiumSectionCard(
                    title: 'Quick Campus Shortcuts',
                    subtitle: 'Jump straight into daily school workflows',
                    icon: Icons.rocket_launch_rounded,
                    accentColor: AppTheme.accent,
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        PremiumQuickActionTile(
                          icon: Icons.school_rounded,
                          label: 'Students',
                          accentColor: AppTheme.indigo,
                          onTap: () => layout.selectMenu(1),
                        ),
                        PremiumQuickActionTile(
                          icon: Icons.fact_check_rounded,
                          label: 'Mark Attendance',
                          accentColor: AppTheme.success,
                          onTap: () => layout.selectMenu(4),
                        ),
                        PremiumQuickActionTile(
                          icon: Icons.payments_rounded,
                          label: 'Collect Fees',
                          accentColor: AppTheme.warning,
                          onTap: () => layout.selectMenu(5),
                        ),
                        PremiumQuickActionTile(
                          icon: Icons.assignment_rounded,
                          label: 'Exams & Results',
                          accentColor: AppTheme.violet,
                          onTap: () => layout.selectMenu(6),
                        ),
                        PremiumQuickActionTile(
                          icon: Icons.cloud_done_rounded,
                          label: 'Google Drive',
                          accentColor: AppTheme.sky,
                          onTap: () => layout.selectMenu(14),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                if (wide)
                  const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: AttendanceOverview()),
                      SizedBox(width: 16),
                      Expanded(child: RecentActivities()),
                    ],
                  )
                else
                  const Column(
                    children: [
                      AttendanceOverview(),
                      SizedBox(height: 16),
                      RecentActivities(),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

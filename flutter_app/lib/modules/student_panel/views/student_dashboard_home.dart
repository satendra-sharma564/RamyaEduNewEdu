import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import 'package:ramyaedu_app/shared/widgets/premium_ui_widgets.dart';
import '../controllers/student_layout_controller.dart';
import '../controllers/student_portal_controllers.dart';

class StudentDashboardHome extends StatelessWidget {
  const StudentDashboardHome({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<StudentPortalDashboardController>()
        ? Get.find<StudentPortalDashboardController>()
        : Get.put(StudentPortalDashboardController());
    final layout = Get.isRegistered<StudentLayoutController>()
        ? Get.find<StudentLayoutController>()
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
          final wide = constraints.maxWidth >= 820;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(() {
                final d = controller.dashboard.value;
                final welcome = d.studentName.isNotEmpty
                    ? 'Welcome, ${d.studentName}'
                    : 'Student Dashboard';
                final subtitle = d.schoolName.isNotEmpty
                    ? '${d.schoolName} • ${d.className}-${d.section} (Adm: ${d.admissionNo})'
                    : 'View your attendance, fees, exam results & timetable.';

                return PremiumHeroBanner(
                  badge: 'STUDENT ACADEMIC HUB',
                  title: welcome,
                  subtitle: subtitle,
                  icon: Icons.school_rounded,
                  gradientColors: const [
                    Color(0xFF0F172A),
                    Color(0xFF0C4A6E),
                    Color(0xFF0284C7),
                  ],
                  onRefresh: controller.fetchDashboard,
                  primaryActionLabel: layout == null ? null : 'Exam Results',
                  primaryActionIcon: Icons.assignment_turned_in_rounded,
                  onPrimaryAction:
                      layout == null ? null : () => layout.selectMenu(3),
                  highlights: [
                    if (d.className.isNotEmpty)
                      ('Class', '${d.className}-${d.section}'),
                    ('Weekly Periods', '${d.timetableCount}'),
                  ],
                );
              }),
              const SizedBox(height: 18),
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
                final d = controller.dashboard.value;
                final cards = [
                  PremiumStatCard(
                    title: 'My Attendance',
                    value: d.totalMarkedDays > 0
                        ? '${d.attendancePercent.toStringAsFixed(1)}%'
                        : 'No records',
                    subtitle:
                        '${d.presentDays}/${d.totalMarkedDays} days present',
                    icon: Icons.fact_check_rounded,
                    color: AppTheme.success,
                    onTap: layout == null ? null : () => layout.selectMenu(1),
                  ),
                  PremiumStatCard(
                    title: 'Pending Fees',
                    value: '₹${d.pendingFeesAmount.toStringAsFixed(0)}',
                    subtitle: 'Paid: ₹${d.paidFeesAmount.toStringAsFixed(0)}',
                    icon: Icons.payments_rounded,
                    color: AppTheme.warning,
                    onTap: layout == null ? null : () => layout.selectMenu(2),
                  ),
                  PremiumStatCard(
                    title: 'Scheduled Exams',
                    value: '${d.examsCount}',
                    subtitle: '${d.className} assessments',
                    icon: Icons.assignment_turned_in_rounded,
                    color: AppTheme.indigo,
                    onTap: layout == null ? null : () => layout.selectMenu(3),
                  ),
                  PremiumStatCard(
                    title: 'Weekly Periods',
                    value: '${d.timetableCount}',
                    subtitle: 'Class timetable slots',
                    icon: Icons.schedule_rounded,
                    color: AppTheme.sky,
                    onTap: layout == null ? null : () => layout.selectMenu(4),
                  ),
                ];

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: cards.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    mainAxisExtent: 118,
                  ),
                  itemBuilder: (_, idx) => cards[idx],
                );
              }),
              const SizedBox(height: 20),
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          _attendanceCard(controller),
                          const SizedBox(height: 16),
                          _quickLinksCard(layout),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(child: _noticesCard(controller)),
                  ],
                )
              else ...[
                _attendanceCard(controller),
                const SizedBox(height: 16),
                _quickLinksCard(layout),
                const SizedBox(height: 16),
                _noticesCard(controller),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _attendanceCard(StudentPortalDashboardController controller) {
    return Obx(() {
      final d = controller.dashboard.value;
      return PremiumSectionCard(
        title: 'Attendance Progress',
        subtitle: 'Your recorded attendance ratio',
        icon: Icons.pie_chart_rounded,
        accentColor: AppTheme.sky,
        child: PremiumAttendanceGauge(
          percent: d.attendancePercent,
          present: d.presentDays,
          total: d.totalMarkedDays,
          emptyLabel: 'Attendance records will show up once classes start.',
          accentColor: AppTheme.sky,
        ),
      );
    });
  }

  Widget _quickLinksCard(StudentLayoutController? layout) {
    final actions = <(int, String, IconData, Color)>[
      (1, 'Attendance History', Icons.fact_check_rounded, AppTheme.success),
      (2, 'Fee Invoices', Icons.payments_rounded, AppTheme.warning),
      (3, 'Exam Results', Icons.assignment_turned_in_rounded, AppTheme.indigo),
      (4, 'Class Timetable', Icons.schedule_rounded, AppTheme.sky),
      (5, 'Notice Board', Icons.campaign_rounded, AppTheme.violet),
    ];

    return PremiumSectionCard(
      title: 'Student Quick Links',
      subtitle: 'Access your daily academic essentials',
      icon: Icons.explore_rounded,
      accentColor: AppTheme.sky,
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: actions
            .map(
              (a) => PremiumQuickActionTile(
                icon: a.$3,
                label: a.$2,
                accentColor: a.$4,
                onTap: layout == null ? null : () => layout.selectMenu(a.$1),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _noticesCard(StudentPortalDashboardController controller) {
    return PremiumSectionCard(
      title: 'School Notices',
      subtitle: 'Important circulars & upcoming events',
      icon: Icons.campaign_rounded,
      accentColor: AppTheme.indigo,
      child: Obx(() {
        final list = controller.dashboard.value.recentNotices;
        if (list.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'No notices published for students yet.',
              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
          );
        }
        return Column(
          children: list
              .map(
                (n) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceMuted,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Row(
                    children: [
                      ErpStatusPill(
                        label: n.priority,
                        color: n.priority == 'Urgent'
                            ? AppTheme.danger
                            : AppTheme.sky,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              n.title,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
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
                    ],
                  ),
                ),
              )
              .toList(),
        );
      }),
    );
  }
}

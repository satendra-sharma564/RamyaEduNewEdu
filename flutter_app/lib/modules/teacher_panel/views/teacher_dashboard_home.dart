import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import 'package:ramyaedu_app/shared/widgets/premium_ui_widgets.dart';
import '../controllers/teacher_dashboard_controller.dart';
import '../controllers/teacher_layout_controller.dart';

class TeacherDashboardHome extends StatelessWidget {
  const TeacherDashboardHome({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<TeacherDashboardController>()
        ? Get.find<TeacherDashboardController>()
        : Get.put(TeacherDashboardController());
    final layout = Get.isRegistered<TeacherLayoutController>()
        ? Get.find<TeacherLayoutController>()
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
                final welcomeName = d.teacherName.isNotEmpty
                    ? 'Welcome, ${d.teacherName}'
                    : 'Teacher Dashboard';
                final subtitle = d.schoolName.isNotEmpty
                    ? '${d.schoolName} (${d.schoolCode}) • ${d.subjectOrDepartment}'
                    : 'Live classroom, attendance & examination summary.';

                return PremiumHeroBanner(
                  badge: 'TEACHER WORKSPACE',
                  title: welcomeName,
                  subtitle: subtitle,
                  icon: Icons.co_present_rounded,
                  gradientColors: const [
                    Color(0xFF0F172A),
                    Color(0xFF134E4A),
                    Color(0xFF0D9488),
                  ],
                  onRefresh: controller.fetchDashboard,
                  primaryActionLabel: layout == null ? null : 'Mark Attendance',
                  primaryActionIcon: Icons.fact_check_rounded,
                  onPrimaryAction:
                      layout == null ? null : () => layout.selectMenu(2),
                  highlights: [
                    ('Assigned Classes', '${d.assignedClasses}'),
                    ('Timetable Periods', '${d.myTimetableCount}'),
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
                    title: 'School Classes',
                    value: '${d.totalClasses}',
                    subtitle: '${d.assignedClasses} assigned as class teacher',
                    icon: Icons.class_rounded,
                    color: AppTheme.indigo,
                    onTap: layout == null ? null : () => layout.selectMenu(1),
                  ),
                  PremiumStatCard(
                    title: 'Total Students',
                    value: '${d.totalStudents}',
                    subtitle: 'Enrolled across school',
                    icon: Icons.groups_rounded,
                    color: AppTheme.sky,
                    onTap: layout == null ? null : () => layout.selectMenu(1),
                  ),
                  PremiumStatCard(
                    title: "Today's Attendance",
                    value: d.markedAttendanceToday > 0
                        ? '${d.attendancePercent.toStringAsFixed(1)}%'
                        : 'Not marked',
                    subtitle: d.markedAttendanceToday > 0
                        ? '${d.presentToday}/${d.markedAttendanceToday} present'
                        : 'Mark daily sheet',
                    icon: Icons.fact_check_rounded,
                    color: AppTheme.success,
                    onTap: layout == null ? null : () => layout.selectMenu(2),
                  ),
                  PremiumStatCard(
                    title: 'Exams / Timetable',
                    value: '${d.totalExams} / ${d.myTimetableCount}',
                    subtitle: 'Exams & scheduled periods',
                    icon: Icons.assignment_rounded,
                    color: AppTheme.warning,
                    onTap: layout == null ? null : () => layout.selectMenu(3),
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
                          _quickActionsCard(layout),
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
                _quickActionsCard(layout),
                const SizedBox(height: 16),
                _noticesCard(controller),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _attendanceCard(TeacherDashboardController controller) {
    return Obx(() {
      final d = controller.dashboard.value;
      return PremiumSectionCard(
        title: 'Daily Attendance Snapshot',
        subtitle: 'Submitted classroom attendance progress',
        icon: Icons.pie_chart_rounded,
        accentColor: const Color(0xFF0D9488),
        child: PremiumAttendanceGauge(
          percent: d.attendancePercent,
          present: d.presentToday,
          total: d.markedAttendanceToday,
          emptyLabel: 'Mark attendance today to view live breakdown.',
          accentColor: const Color(0xFF0D9488),
        ),
      );
    });
  }

  Widget _quickActionsCard(TeacherLayoutController? layout) {
    final actions = <(int, String, IconData, Color)>[
      (1, 'View Classes & Students', Icons.class_rounded, AppTheme.indigo),
      (2, 'Mark Attendance', Icons.fact_check_rounded, AppTheme.success),
      (3, 'Enter Exam Marks', Icons.assignment_rounded, AppTheme.warning),
      (4, 'View Timetable', Icons.schedule_rounded, AppTheme.sky),
      (5, 'Notice Board', Icons.campaign_rounded, AppTheme.violet),
    ];

    return PremiumSectionCard(
      title: 'Quick Teacher Actions',
      subtitle: 'One-click access to classroom workflows',
      icon: Icons.bolt_rounded,
      accentColor: const Color(0xFF0D9488),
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

  Widget _noticesCard(TeacherDashboardController controller) {
    return PremiumSectionCard(
      title: 'Recent Notices',
      subtitle: 'Circulars and announcements from administration',
      icon: Icons.campaign_rounded,
      accentColor: AppTheme.indigo,
      child: Obx(() {
        final list = controller.dashboard.value.recentNotices;
        if (list.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'No school circulars posted for teachers yet.',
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
                            : AppTheme.indigo,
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

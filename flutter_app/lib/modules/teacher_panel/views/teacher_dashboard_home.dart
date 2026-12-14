import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/teacher_dashboard_controller.dart';
import '../controllers/teacher_layout_controller.dart';

class TeacherDashboardHome extends StatelessWidget {
  const TeacherDashboardHome({super.key});

  Widget _statCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Card(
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
                mainAxisAlignment: MainAxisAlignment.center,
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
                      fontSize: 10,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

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

                return ErpPageHeader(
                  title: welcomeName,
                  subtitle: subtitle,
                  icon: Icons.dashboard_outlined,
                  onRefresh: controller.fetchDashboard,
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
                  _statCard(
                    title: 'School Classes',
                    value: '${d.totalClasses}',
                    subtitle: '${d.assignedClasses} assigned as class teacher',
                    icon: Icons.class_outlined,
                    color: AppTheme.primary,
                  ),
                  _statCard(
                    title: 'Total Students',
                    value: '${d.totalStudents}',
                    subtitle: 'Enrolled across school',
                    icon: Icons.groups_outlined,
                    color: Colors.indigo,
                  ),
                  _statCard(
                    title: "Today's Attendance",
                    value: d.markedAttendanceToday > 0
                        ? '${d.attendancePercent.toStringAsFixed(1)}%'
                        : 'Not marked',
                    subtitle: d.markedAttendanceToday > 0
                        ? '${d.presentToday}/${d.markedAttendanceToday} present'
                        : 'Mark daily sheet',
                    icon: Icons.fact_check_outlined,
                    color: Colors.green,
                  ),
                  _statCard(
                    title: 'Exams / Timetable',
                    value: '${d.totalExams} / ${d.myTimetableCount}',
                    subtitle: 'Exams & scheduled periods',
                    icon: Icons.assignment_outlined,
                    color: Colors.orange,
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
                    mainAxisExtent: 120,
                  ),
                  itemBuilder: (_, idx) => cards[idx],
                );
              }),
              const SizedBox(height: 20),
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _quickActionsCard(layout)),
                    const SizedBox(width: 16),
                    Expanded(child: _noticesCard(controller)),
                  ],
                )
              else ...[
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

  Widget _quickActionsCard(TeacherLayoutController? layout) {
    final actions = <(int, String, IconData)>[
      (1, 'View Classes & Students', Icons.class_outlined),
      (2, 'Mark Attendance', Icons.fact_check_outlined),
      (3, 'Enter Exam Marks', Icons.assignment_outlined),
      (4, 'View Timetable', Icons.schedule_outlined),
      (5, 'Notice Board', Icons.campaign_outlined),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quick Teacher Actions',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: actions
                  .map(
                    (a) => ActionChip(
                      avatar: Icon(a.$3, size: 16, color: AppTheme.primary),
                      label: Text(a.$2),
                      onPressed: layout == null
                          ? null
                          : () => layout.selectMenu(a.$1),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _noticesCard(TeacherDashboardController controller) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Recent Notices',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Obx(() {
              final list = controller.dashboard.value.recentNotices;
              if (list.isEmpty) {
                return const Text(
                  'No school circulars posted for teachers yet.',
                  style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                );
              }
              return Column(
                children: list
                    .map(
                      (n) => ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: ErpStatusPill(
                          label: n.priority,
                          color: n.priority == 'Urgent'
                              ? Colors.red
                              : AppTheme.primary,
                        ),
                        title: Text(
                          n.title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          n.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
              );
            }),
          ],
        ),
      ),
    );
  }
}

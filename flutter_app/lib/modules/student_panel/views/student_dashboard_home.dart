import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/student_layout_controller.dart';
import '../controllers/student_portal_controllers.dart';

class StudentDashboardHome extends StatelessWidget {
  const StudentDashboardHome({super.key});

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
                return ErpPageHeader(
                  title: welcome,
                  subtitle: subtitle,
                  icon: Icons.school_outlined,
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
                    title: 'My Attendance',
                    value: d.totalMarkedDays > 0
                        ? '${d.attendancePercent.toStringAsFixed(1)}%'
                        : 'No records',
                    subtitle:
                        '${d.presentDays}/${d.totalMarkedDays} days present',
                    icon: Icons.fact_check_outlined,
                    color: Colors.green,
                  ),
                  _statCard(
                    title: 'Pending Fees',
                    value: '₹${d.pendingFeesAmount.toStringAsFixed(0)}',
                    subtitle: 'Paid: ₹${d.paidFeesAmount.toStringAsFixed(0)}',
                    icon: Icons.payments_outlined,
                    color: Colors.orange,
                  ),
                  _statCard(
                    title: 'Scheduled Exams',
                    value: '${d.examsCount}',
                    subtitle: '${d.className} assessments',
                    icon: Icons.assignment_turned_in_outlined,
                    color: AppTheme.primary,
                  ),
                  _statCard(
                    title: 'Weekly Periods',
                    value: '${d.timetableCount}',
                    subtitle: 'Class timetable slots',
                    icon: Icons.schedule_outlined,
                    color: Colors.indigo,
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
                    Expanded(child: _quickLinksCard(layout)),
                    const SizedBox(width: 16),
                    Expanded(child: _noticesCard(controller)),
                  ],
                )
              else ...[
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

  Widget _quickLinksCard(StudentLayoutController? layout) {
    final actions = <(int, String, IconData)>[
      (1, 'Attendance History', Icons.fact_check_outlined),
      (2, 'Fee Invoices', Icons.payments_outlined),
      (3, 'Exam Results', Icons.assignment_turned_in_outlined),
      (4, 'Class Timetable', Icons.schedule_outlined),
      (5, 'Notice Board', Icons.campaign_outlined),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Student Quick Links',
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

  Widget _noticesCard(StudentPortalDashboardController controller) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'School Notices',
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
                  'No notices published for students yet.',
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

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import 'package:ramyaedu_app/shared/widgets/premium_ui_widgets.dart';
import '../controllers/parent_layout_controller.dart';
import '../controllers/parent_portal_controllers.dart';

class ParentDashboardHome extends StatelessWidget {
  const ParentDashboardHome({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ParentPortalDashboardController>()
        ? Get.find<ParentPortalDashboardController>()
        : Get.put(ParentPortalDashboardController());
    final layout = Get.isRegistered<ParentLayoutController>()
        ? Get.find<ParentLayoutController>()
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
                final child = d.selectedChild;
                final title = d.parentName.isNotEmpty
                    ? 'Welcome, ${d.parentName}'
                    : 'Parent Dashboard';
                final subtitle = child != null
                    ? 'Viewing ${child.name} (${child.className}-${child.section}, Adm: ${child.admissionNo}) • ${d.schoolName}'
                    : 'Track your child attendance, fee invoices, exam marks & notices.';

                return PremiumHeroBanner(
                  badge: 'FAMILY CONNECT PORTAL',
                  title: title,
                  subtitle: subtitle,
                  icon: Icons.family_restroom_rounded,
                  gradientColors: const [
                    Color(0xFF0F172A),
                    Color(0xFF78350F),
                    Color(0xFFD97706),
                  ],
                  onRefresh: controller.fetchDashboard,
                  primaryActionLabel: layout == null ? null : 'Fee Invoices',
                  primaryActionIcon: Icons.payments_rounded,
                  onPrimaryAction:
                      layout == null ? null : () => layout.selectMenu(2),
                  highlights: [
                    if (child != null) ('Student', child.name),
                    if (d.children.length > 1)
                      ('Linked Children', '${d.children.length}'),
                  ],
                );
              }),
              const SizedBox(height: 16),
              Obx(() {
                final children = controller.dashboard.value.children;
                if (children.length <= 1) return const SizedBox.shrink();
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(14),
                  decoration: AppTheme.elevatedCardDecoration,
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text(
                        'Select Child:',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      ...children.map((c) {
                        final active = controller.selectedChildId.value ==
                                c.studentId ||
                            (controller.selectedChildId.value.isEmpty &&
                                c == children.first);
                        return ChoiceChip(
                          selected: active,
                          showCheckmark: false,
                          label:
                              Text('${c.name} (${c.className}-${c.section})'),
                          labelStyle: TextStyle(
                            color: active ? Colors.white : AppTheme.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                          ),
                          selectedColor: AppTheme.warning,
                          onSelected: (_) =>
                              controller.selectChild(c.studentId),
                        );
                      }),
                    ],
                  ),
                );
              }),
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
                    title: 'Child Attendance',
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
                    subtitle: 'Assessments & results',
                    icon: Icons.assignment_turned_in_rounded,
                    color: AppTheme.indigo,
                    onTap: layout == null ? null : () => layout.selectMenu(3),
                  ),
                  PremiumStatCard(
                    title: 'Messages & Notices',
                    value:
                        '${d.recentNotices.length + d.recentCommunications.length}',
                    subtitle: 'School circulars & updates',
                    icon: Icons.campaign_rounded,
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
                    Expanded(child: _updatesCard(controller)),
                  ],
                )
              else ...[
                _attendanceCard(controller),
                const SizedBox(height: 16),
                _quickLinksCard(layout),
                const SizedBox(height: 16),
                _updatesCard(controller),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _attendanceCard(ParentPortalDashboardController controller) {
    return Obx(() {
      final d = controller.dashboard.value;
      return PremiumSectionCard(
        title: 'Child Attendance Overview',
        subtitle: 'Recorded attendance for selected child',
        icon: Icons.pie_chart_rounded,
        accentColor: AppTheme.warning,
        child: PremiumAttendanceGauge(
          percent: d.attendancePercent,
          present: d.presentDays,
          total: d.totalMarkedDays,
          emptyLabel: 'Attendance summary will appear once sheets are marked.',
          accentColor: AppTheme.success,
        ),
      );
    });
  }

  Widget _quickLinksCard(ParentLayoutController? layout) {
    final actions = <(int, String, IconData, Color)>[
      (1, 'Child Attendance', Icons.fact_check_rounded, AppTheme.success),
      (2, 'Fee Invoices', Icons.payments_rounded, AppTheme.warning),
      (3, 'Exam Results', Icons.assignment_turned_in_rounded, AppTheme.indigo),
      (4, 'Notices & Updates', Icons.campaign_rounded, AppTheme.sky),
    ];

    return PremiumSectionCard(
      title: 'Parent Quick Links',
      subtitle: 'Stay connected with school academics & billing',
      icon: Icons.explore_rounded,
      accentColor: AppTheme.warning,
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

  Widget _updatesCard(ParentPortalDashboardController controller) {
    return PremiumSectionCard(
      title: 'Recent School Updates',
      subtitle: 'Circulars and broadcasts from your school',
      icon: Icons.campaign_rounded,
      accentColor: AppTheme.indigo,
      child: Obx(() {
        final d = controller.dashboard.value;
        if (d.recentNotices.isEmpty && d.recentCommunications.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'No school circulars or parent broadcasts yet.',
              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
          );
        }
        return Column(
          children: [
            ...d.recentNotices.map(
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
                            ),
                          ),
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
            ),
            ...d.recentCommunications.map(
              (c) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceMuted,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(
                  children: [
                    const ErpStatusPill(
                      label: 'Message',
                      color: Colors.teal,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.subject,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            c.message,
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
            ),
          ],
        );
      }),
    );
  }
}

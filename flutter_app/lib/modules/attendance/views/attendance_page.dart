import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/modules/students/controllers/student_controller.dart';
import 'package:ramyaedu_app/modules/students/models/student_model.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import 'package:ramyaedu_app/shared/widgets/premium_ui_widgets.dart';
import '../controllers/attendance_controller.dart';

class AttendancePage extends StatelessWidget {
  const AttendancePage({super.key});

  String _fmtDate(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  Future<void> _pickSingleDate(
    BuildContext context,
    AttendanceController controller,
  ) async {
    final initial = DateTime.tryParse(controller.selectedDate.value) ??
        DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) {
      controller.selectedDate.value = _fmtDate(picked);
      await controller.fetchAttendance();
    }
  }

  Future<void> _pickRangeDate(
    BuildContext context,
    AttendanceController controller, {
    required bool isStart,
  }) async {
    final current =
        isStart ? controller.historyStartDate.value : controller.historyEndDate.value;
    final initial = DateTime.tryParse(current) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) {
      final formatted = _fmtDate(picked);
      if (isStart) {
        controller.historyStartDate.value = formatted;
      } else {
        controller.historyEndDate.value = formatted;
      }
      await controller.fetchDateWiseHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    final stuCtrl = Get.isRegistered<StudentController>()
        ? Get.find<StudentController>()
        : Get.put(StudentController());
    final controller = Get.isRegistered<AttendanceController>()
        ? Get.find<AttendanceController>()
        : Get.put(AttendanceController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() {
            final tab = controller.activeTab.value;
            return ErpPageHeader(
              title: 'Attendance',
              subtitle:
                  'Review teacher-submitted sheets, find records date-wise & download CSV reports.',
              icon: Icons.fact_check_rounded,
              onRefresh: tab == 0
                  ? controller.fetchAttendance
                  : controller.fetchDateWiseHistory,
              actionLabel: controller.isExporting.value
                  ? 'Exporting...'
                  : 'Download Report',
              onAction: controller.isExporting.value
                  ? null
                  : () => controller.downloadReport(dateRangeMode: tab == 1),
            );
          }),
          const SizedBox(height: 18),
          Obx(() {
            final tab = controller.activeTab.value;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _tabButton(
                  label: 'Daily Sheet & Mark',
                  icon: Icons.today_rounded,
                  selected: tab == 0,
                  onTap: () => controller.activeTab.value = 0,
                ),
                _tabButton(
                  label: 'Date-Wise Sheets & Reports',
                  icon: Icons.date_range_rounded,
                  selected: tab == 1,
                  onTap: () {
                    controller.activeTab.value = 1;
                    if (controller.historySheets.isEmpty) {
                      controller.fetchDateWiseHistory();
                    }
                  },
                ),
              ],
            );
          }),
          const SizedBox(height: 18),
          Obx(() {
            if (controller.activeTab.value == 1) {
              return _buildHistoryAndReportsTab(context, stuCtrl, controller);
            }
            return _buildDailyTab(context, stuCtrl, controller);
          }),
        ],
      ),
    );
  }

  Widget _tabButton({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onTap(),
      avatar: Icon(
        icon,
        size: 17,
        color: selected ? Colors.white : AppTheme.indigo,
      ),
      label: Text(label),
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppTheme.textPrimary,
        fontWeight: FontWeight.w700,
        fontSize: 13,
      ),
      selectedColor: AppTheme.indigo,
      backgroundColor: AppTheme.surface,
      side: BorderSide(color: selected ? AppTheme.indigo : AppTheme.border),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    );
  }

  Widget _buildDailyTab(
    BuildContext context,
    StudentController stuCtrl,
    AttendanceController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(() {
          if (controller.errorMessage.value.isNotEmpty) {
            return ErpErrorBanner(
              message: controller.errorMessage.value,
              onRetry: controller.fetchAttendance,
            );
          }
          return const SizedBox.shrink();
        }),
        Container(
          width: double.infinity,
          decoration: AppTheme.elevatedCardDecoration,
          padding: const EdgeInsets.all(18),
          child: Obx(() {
            final classes = <String>{
              'All',
              ...stuCtrl.students.map((s) => s.className),
              ...controller.recentSheets
                  .map((s) => s.className)
                  .where((c) => c.isNotEmpty),
            }.toList();
            final sections = <String>{
              'All',
              ...stuCtrl.students.map((s) => s.section),
              ...controller.recentSheets
                  .map((s) => s.section)
                  .where((c) => c.isNotEmpty),
            }.toList();

            final today = _fmtDate(DateTime.now());
            final yesterday =
                _fmtDate(DateTime.now().subtract(const Duration(days: 1)));

            return Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _pickSingleDate(context, controller),
                  icon: const Icon(Icons.calendar_today_rounded, size: 17),
                  label: Text('Date: ${controller.selectedDate.value}'),
                ),
                ActionChip(
                  label: const Text('Today'),
                  backgroundColor: controller.selectedDate.value == today
                      ? AppTheme.indigo.withOpacity(0.12)
                      : AppTheme.surfaceMuted,
                  onPressed: () {
                    controller.selectedDate.value = today;
                    controller.fetchAttendance();
                  },
                ),
                ActionChip(
                  label: const Text('Yesterday'),
                  backgroundColor: controller.selectedDate.value == yesterday
                      ? AppTheme.indigo.withOpacity(0.12)
                      : AppTheme.surfaceMuted,
                  onPressed: () {
                    controller.selectedDate.value = yesterday;
                    controller.fetchAttendance();
                  },
                ),
                DropdownButton<String>(
                  value: classes.contains(controller.selectedClass.value)
                      ? controller.selectedClass.value
                      : 'All',
                  items: classes
                      .map((c) => DropdownMenuItem(
                          value: c,
                          child: Text(c == 'All' ? 'All Classes' : c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) controller.selectedClass.value = v;
                  },
                ),
                DropdownButton<String>(
                  value: sections.contains(controller.selectedSection.value)
                      ? controller.selectedSection.value
                      : 'All',
                  items: sections
                      .map((s) => DropdownMenuItem(
                          value: s,
                          child:
                              Text(s == 'All' ? 'All Sections' : 'Section $s')))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) controller.selectedSection.value = v;
                  },
                ),
                ElevatedButton.icon(
                  onPressed: controller.isSubmitting.value
                      ? null
                      : controller.submitAttendance,
                  icon: const Icon(Icons.check_circle_outline_rounded),
                  label: Text(controller.isSubmitting.value
                      ? 'Saving...'
                      : 'Submit Attendance'),
                ),
              ],
            );
          }),
        ),
        const SizedBox(height: 16),
        Obx(() => _buildSheetSubmissionBanner(controller)),
        const SizedBox(height: 16),
        Obx(() => _buildDailySummaryRow(stuCtrl, controller)),
        const SizedBox(height: 16),
        Obx(() {
          if (controller.isLoading.value && stuCtrl.students.isEmpty) {
            return Container(
              decoration: AppTheme.elevatedCardDecoration,
              padding: const EdgeInsets.all(40),
              child: const Center(child: CircularProgressIndicator()),
            );
          }

          final roster = _filteredRoster(stuCtrl.students, controller);
          if (roster.isEmpty) {
            return const ErpEmptyState(
              icon: Icons.fact_check_outlined,
              title: 'No students matching this class/section',
              subtitle:
                  'Add students under Student Management or adjust filters.',
            );
          }

          return Container(
            decoration: AppTheme.elevatedCardDecoration,
            clipBehavior: Clip.antiAlias,
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: roster.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final stu = roster[index];
                return Obx(() {
                  final st = controller.statusFor(
                    stu.id,
                    admissionNo: stu.admissionNo,
                  );
                  final isSaved = controller.isSavedForStudent(
                    stu.id,
                    stu.admissionNo,
                  );
                  final statusColor = st == 'Present'
                      ? AppTheme.success
                      : st == 'Absent'
                          ? AppTheme.danger
                          : AppTheme.warning;

                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: LayoutBuilder(
                      builder: (context, rowBox) {
                        final compact = rowBox.maxWidth < 600;
                        final info = Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                stu.name.isNotEmpty
                                    ? stu.name[0].toUpperCase()
                                    : 'S',
                                style: TextStyle(
                                  color: statusColor,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          stu.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                      if (isSaved) ...[
                                        const SizedBox(width: 8),
                                        ErpStatusPill(
                                          label: 'Saved: $st',
                                          color: statusColor,
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${stu.admissionNo} • ${stu.className} - ${stu.section}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );

                        final controls = SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(value: 'Present', label: Text('P')),
                            ButtonSegment(value: 'Absent', label: Text('A')),
                            ButtonSegment(value: 'Late', label: Text('L')),
                          ],
                          selected: {st},
                          onSelectionChanged: (sel) => controller.setStatus(
                            stu.id,
                            sel.first,
                            admissionNo: stu.admissionNo,
                          ),
                        );

                        if (compact) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              info,
                              const SizedBox(height: 10),
                              Align(
                                alignment: Alignment.centerRight,
                                child: controls,
                              ),
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(child: info),
                            const SizedBox(width: 12),
                            controls,
                          ],
                        );
                      },
                    ),
                  );
                });
              },
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSheetSubmissionBanner(AttendanceController controller) {
    final matching = controller.matchingSheetsForSelectedFilter;
    final allOnDate = controller.recentSheets;

    if (matching.isNotEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.success.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.success.withOpacity(0.30)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.verified_rounded,
                  color: AppTheme.success,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    matching.length == 1
                        ? 'Attendance Submitted (${matching.first.className} - ${matching.first.section})'
                        : '${matching.length} Attendance Sheets Submitted on ${controller.selectedDate.value}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => controller.downloadReport(
                    singleSheet: matching.length == 1 ? matching.first : null,
                  ),
                  icon: const Icon(Icons.download_rounded, size: 17),
                  label: const Text('Download CSV'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: matching.map((s) {
                final time = s.formattedUpdatedAt;
                return ErpStatusPill(
                  label:
                      '${s.className}-${s.section} • ${s.markedByDisplay}${time.isNotEmpty ? ' • $time' : ''}',
                  color: s.markedByRole == 'teacher'
                      ? const Color(0xFF0D9488)
                      : AppTheme.indigo,
                );
              }).toList(),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.warning.withOpacity(0.09),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.warning.withOpacity(0.32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.pending_actions_rounded,
                color: AppTheme.warning,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'No saved attendance sheet found for ${controller.selectedDate.value} (${controller.selectedClass.value} / ${controller.selectedSection.value}).',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          if (allOnDate.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'Saved on this date:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  ),
                ),
                ...allOnDate.map(
                  (s) => ActionChip(
                    avatar: const Icon(Icons.open_in_new_rounded, size: 15),
                    label: Text(
                      '${s.className}-${s.section} (${s.markedByDisplay})',
                    ),
                    onPressed: () => controller.openSavedSheet(s),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDailySummaryRow(
    StudentController stuCtrl,
    AttendanceController controller,
  ) {
    final roster = _filteredRoster(stuCtrl.students, controller);
    final sheets = controller.matchingSheetsForSelectedFilter;
    final hasSaved = sheets.isNotEmpty;

    int present = 0;
    int absent = 0;
    int late = 0;
    if (hasSaved && roster.isEmpty) {
      for (final s in sheets) {
        present += s.presentCount;
        absent += s.absentCount;
        late += s.lateCount;
      }
    } else {
      for (final stu in roster) {
        final st = controller.statusFor(stu.id, admissionNo: stu.admissionNo);
        if (st == 'Absent') {
          absent++;
        } else if (st == 'Late') {
          late++;
        } else {
          present++;
        }
      }
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth >= 520
                ? 2
                : 1;
        final cards = [
          PremiumStatCard(
            title: 'Students in Scope',
            value: '${roster.isNotEmpty ? roster.length : (present + absent + late)}',
            subtitle: controller.selectedDate.value,
            icon: Icons.groups_rounded,
            color: AppTheme.indigo,
          ),
          PremiumStatCard(
            title: 'Present',
            value: '$present',
            subtitle: hasSaved ? 'Recorded status' : 'Draft count',
            icon: Icons.check_circle_rounded,
            color: AppTheme.success,
          ),
          PremiumStatCard(
            title: 'Absent',
            value: '$absent',
            subtitle: hasSaved ? 'Recorded status' : 'Draft count',
            icon: Icons.cancel_rounded,
            color: AppTheme.danger,
          ),
          PremiumStatCard(
            title: 'Late',
            value: '$late',
            subtitle: hasSaved ? 'Recorded status' : 'Draft count',
            icon: Icons.schedule_rounded,
            color: AppTheme.warning,
          ),
        ];

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cards.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            mainAxisExtent: 108,
          ),
          itemBuilder: (_, idx) => cards[idx],
        );
      },
    );
  }

  Widget _buildHistoryAndReportsTab(
    BuildContext context,
    StudentController stuCtrl,
    AttendanceController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(() {
          if (controller.historyError.value.isNotEmpty) {
            return ErpErrorBanner(
              message: controller.historyError.value,
              onRetry: controller.fetchDateWiseHistory,
            );
          }
          return const SizedBox.shrink();
        }),
        Container(
          width: double.infinity,
          decoration: AppTheme.elevatedCardDecoration,
          padding: const EdgeInsets.all(18),
          child: Obx(() {
            final classes = <String>{
              'All',
              ...stuCtrl.students.map((s) => s.className),
              ...controller.historySheets
                  .map((s) => s.className)
                  .where((c) => c.isNotEmpty),
            }.toList();
            final sections = <String>{
              'All',
              ...stuCtrl.students.map((s) => s.section),
              ...controller.historySheets
                  .map((s) => s.section)
                  .where((c) => c.isNotEmpty),
            }.toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Date-Wise Attendance Lookup & CSV Export',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () =>
                          _pickRangeDate(context, controller, isStart: true),
                      icon: const Icon(Icons.date_range_rounded, size: 17),
                      label: Text('From: ${controller.historyStartDate.value}'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () =>
                          _pickRangeDate(context, controller, isStart: false),
                      icon: const Icon(Icons.event_rounded, size: 17),
                      label: Text('To: ${controller.historyEndDate.value}'),
                    ),
                    DropdownButton<String>(
                      value: classes.contains(controller.historyClass.value)
                          ? controller.historyClass.value
                          : 'All',
                      items: classes
                          .map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(c == 'All' ? 'All Classes' : c)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          controller.historyClass.value = v;
                          controller.fetchDateWiseHistory();
                        }
                      },
                    ),
                    DropdownButton<String>(
                      value: sections.contains(controller.historySection.value)
                          ? controller.historySection.value
                          : 'All',
                      items: sections
                          .map((s) => DropdownMenuItem(
                              value: s,
                              child: Text(
                                  s == 'All' ? 'All Sections' : 'Section $s')))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          controller.historySection.value = v;
                          controller.fetchDateWiseHistory();
                        }
                      },
                    ),
                    ElevatedButton.icon(
                      onPressed: controller.isLoadingHistory.value
                          ? null
                          : controller.fetchDateWiseHistory,
                      icon: const Icon(Icons.search_rounded, size: 18),
                      label: const Text('Find Records'),
                    ),
                    OutlinedButton.icon(
                      onPressed: controller.isExporting.value
                          ? null
                          : () => controller.downloadReport(dateRangeMode: true),
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: const Text('Download Range CSV'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  onChanged: (v) => controller.historyQuery.value = v,
                  decoration: const InputDecoration(
                    hintText:
                        'Filter loaded sheets by date, class, teacher name, student name or admission no...',
                    prefixIcon: Icon(Icons.search_rounded, color: AppTheme.indigo),
                  ),
                ),
              ],
            );
          }),
        ),
        const SizedBox(height: 18),
        Obx(() {
          if (controller.isLoadingHistory.value &&
              controller.historySheets.isEmpty) {
            return Container(
              decoration: AppTheme.elevatedCardDecoration,
              padding: const EdgeInsets.all(40),
              child: const Center(child: CircularProgressIndicator()),
            );
          }

          final sheets = controller.filteredHistorySheets;
          if (sheets.isEmpty) {
            return const ErpEmptyState(
              icon: Icons.event_busy_rounded,
              title: 'No attendance sheets found in this date range',
              subtitle:
                  'Adjust the From/To dates or wait for teachers to submit daily attendance.',
            );
          }

          return Column(
            children: sheets.map((sheet) {
              final expanded = controller.expandedSheetIds.contains(sheet.id);
              final teacherMarked = sheet.markedByRole == 'teacher';
              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                decoration: AppTheme.elevatedCardDecoration,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryActionGradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              Text(
                                sheet.date,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '${sheet.className}-${sheet.section}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  ErpStatusPill(
                                    label: sheet.markedByDisplay,
                                    color: teacherMarked
                                        ? const Color(0xFF0D9488)
                                        : AppTheme.indigo,
                                  ),
                                  ErpStatusPill(
                                    label: 'Present: ${sheet.presentCount}',
                                    color: AppTheme.success,
                                  ),
                                  ErpStatusPill(
                                    label: 'Absent: ${sheet.absentCount}',
                                    color: AppTheme.danger,
                                  ),
                                  if (sheet.lateCount > 0)
                                    ErpStatusPill(
                                      label: 'Late: ${sheet.lateCount}',
                                      color: AppTheme.warning,
                                    ),
                                ],
                              ),
                              if (sheet.formattedUpdatedAt.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  'Last saved: ${sheet.formattedUpdatedAt} • ${sheet.totalCount} students',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () =>
                                  controller.toggleExpandedSheet(sheet.id),
                              icon: Icon(
                                expanded
                                    ? Icons.expand_less_rounded
                                    : Icons.expand_more_rounded,
                                size: 18,
                              ),
                              label: Text(expanded ? 'Hide' : 'Details'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => controller.openSavedSheet(sheet),
                              icon: const Icon(Icons.edit_calendar_rounded,
                                  size: 16),
                              label: const Text('Open'),
                            ),
                            IconButton(
                              tooltip: 'Download Sheet CSV',
                              onPressed: () =>
                                  controller.downloadReport(singleSheet: sheet),
                              icon: const Icon(
                                Icons.download_rounded,
                                color: AppTheme.indigo,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (expanded) ...[
                      const SizedBox(height: 14),
                      const Divider(),
                      const SizedBox(height: 10),
                      ...sheet.records.map((rec) {
                        final stColor = rec.status == 'Present'
                            ? AppTheme.success
                            : rec.status == 'Absent'
                                ? AppTheme.danger
                                : AppTheme.warning;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${rec.studentName} (${rec.admissionNo})',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              ErpStatusPill(label: rec.status, color: stColor),
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              );
            }).toList(),
          );
        }),
      ],
    );
  }

  List<StudentModel> _filteredRoster(
    List<StudentModel> all,
    AttendanceController controller,
  ) {
    return all.where((s) {
      final cOk = controller.selectedClass.value == 'All' ||
          s.className == controller.selectedClass.value;
      final sOk = controller.selectedSection.value == 'All' ||
          s.section == controller.selectedSection.value;
      return cOk && sOk;
    }).toList();
  }
}

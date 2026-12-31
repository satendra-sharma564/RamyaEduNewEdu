import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/teacher_attendance_controller.dart';
import '../controllers/teacher_classes_controller.dart';

class TeacherAttendancePage extends StatelessWidget {
  const TeacherAttendancePage({super.key});

  Future<void> _pickDate(
    BuildContext context,
    TeacherAttendanceController controller,
  ) async {
    final initial = DateTime.tryParse(controller.selectedDate.value) ??
        DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 7)),
    );
    if (picked != null) {
      controller.selectedDate.value = picked.toIso8601String().split('T').first;
      await controller.fetchAttendance();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<TeacherAttendanceController>()
        ? Get.find<TeacherAttendanceController>()
        : Get.put(TeacherAttendanceController());
    final clsCtrl = Get.isRegistered<TeacherClassesController>()
        ? Get.find<TeacherClassesController>()
        : Get.put(TeacherClassesController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'Mark Attendance',
            subtitle:
                'Select class, section & date to mark student daily attendance.',
            icon: Icons.fact_check_outlined,
            onRefresh: controller.fetchAttendance,
          ),
          const SizedBox(height: 18),
          Obx(() {
            if (controller.errorMessage.value.isNotEmpty) {
              return ErpErrorBanner(
                message: controller.errorMessage.value,
                onRetry: controller.fetchAttendance,
              );
            }
            return const SizedBox.shrink();
          }),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Obx(() {
                final classes = <String>{
                  'All',
                  ...clsCtrl.students.map((s) => s.className),
                }.toList();
                final sections = <String>{
                  'All',
                  ...clsCtrl.students.map((s) => s.section),
                }.toList();

                return Wrap(
                  spacing: 14,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _pickDate(context, controller),
                      icon: const Icon(Icons.calendar_today_outlined, size: 18),
                      label: Text('Date: ${controller.selectedDate.value}'),
                    ),
                    DropdownButton<String>(
                      value: classes.contains(controller.selectedClass.value)
                          ? controller.selectedClass.value
                          : 'All',
                      items: classes
                          .map((c) => DropdownMenuItem(
                                value: c,
                                child: Text(c == 'All' ? 'All Classes' : c),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) controller.selectedClass.value = v;
                      },
                    ),
                    DropdownButton<String>(
                      value:
                          sections.contains(controller.selectedSection.value)
                              ? controller.selectedSection.value
                              : 'All',
                      items: sections
                          .map((s) => DropdownMenuItem(
                                value: s,
                                child: Text(
                                    s == 'All' ? 'All Sections' : 'Section $s'),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) controller.selectedSection.value = v;
                      },
                    ),
                    ElevatedButton.icon(
                      onPressed: controller.isSubmitting.value
                          ? null
                          : controller.submitAttendance,
                      icon: const Icon(Icons.check_circle_outline),
                      label: Text(
                        controller.isSubmitting.value
                            ? 'Saving...'
                            : 'Submit Attendance',
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
          const SizedBox(height: 18),
          Obx(() {
            final roster = controller.studentRoster;
            if (controller.isLoading.value && roster.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                ),
              );
            }
            if (roster.isEmpty) {
              return const ErpEmptyState(
                icon: Icons.fact_check_outlined,
                title: 'No students matching this class/section',
                subtitle: 'Adjust filters or wait for School Admin to enroll students.',
              );
            }

            return Card(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: roster.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, index) {
                  final stu = roster[index];
                  return Obx(() {
                    final st = controller.statusFor(
                      stu.id,
                      admissionNo: stu.admissionNo,
                    );
                    return ListTile(
                      title: Text(
                        stu.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        '${stu.admissionNo} • ${stu.className}-${stu.section}',
                      ),
                      trailing: SegmentedButton<String>(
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
                      ),
                    );
                  });
                },
              ),
            );
          }),
        ],
      ),
    );
  }
}

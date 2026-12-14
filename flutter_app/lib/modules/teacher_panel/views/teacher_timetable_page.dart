import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/teacher_timetable_controller.dart';

class TeacherTimetablePage extends StatelessWidget {
  const TeacherTimetablePage({super.key});

  static const List<String> _days = [
    'All',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<TeacherTimetableController>()
        ? Get.find<TeacherTimetableController>()
        : Get.put(TeacherTimetableController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'Timetable',
            subtitle: 'View weekly class schedules, rooms, and assigned periods.',
            icon: Icons.schedule_outlined,
            onRefresh: controller.fetchTimetable,
          ),
          const SizedBox(height: 16),
          Obx(
            () => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _days
                  .map(
                    (d) => ChoiceChip(
                      label: Text(d),
                      selected: controller.selectedDay.value == d,
                      onSelected: (_) => controller.selectedDay.value = d,
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),
          Obx(() {
            if (controller.errorMessage.value.isNotEmpty) {
              return ErpErrorBanner(
                message: controller.errorMessage.value,
                onRetry: controller.fetchTimetable,
              );
            }
            if (controller.isLoading.value && controller.slots.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                ),
              );
            }
            final rows = controller.filteredSlots;
            if (rows.isEmpty) {
              return const ErpEmptyState(
                icon: Icons.schedule_outlined,
                title: 'No timetable periods found',
                subtitle:
                    'Periods configured by School Admin will appear here.',
              );
            }

            return Card(
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('DAY')),
                    DataColumn(label: Text('PERIOD')),
                    DataColumn(label: Text('TIME')),
                    DataColumn(label: Text('CLASS')),
                    DataColumn(label: Text('SUBJECT')),
                    DataColumn(label: Text('TEACHER')),
                    DataColumn(label: Text('ROOM')),
                  ],
                  rows: rows.map((slot) {
                    return DataRow(
                      cells: [
                        DataCell(Text(slot.dayOfWeek)),
                        DataCell(Text('#${slot.periodNumber}')),
                        DataCell(Text('${slot.startTime} - ${slot.endTime}')),
                        DataCell(Text('${slot.className}-${slot.section}')),
                        DataCell(Text(
                          slot.subject,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        )),
                        DataCell(Text(slot.teacherName)),
                        DataCell(Text(slot.roomNo.isEmpty ? '-' : slot.roomNo)),
                      ],
                    );
                  }).toList(),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

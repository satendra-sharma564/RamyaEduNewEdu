import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/timetable_controller.dart';
import '../models/timetable_slot_model.dart';

class TimetablePage extends StatelessWidget {
  const TimetablePage({super.key});

  static const List<String> _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  Future<void> _openForm(
    BuildContext context,
    TimetableController controller,
  ) async {
    final formKey = GlobalKey<FormState>();
    final classCtrl = TextEditingController(text: 'Class 10');
    final secCtrl = TextEditingController(text: 'A');
    final periodCtrl = TextEditingController(text: '1');
    final startCtrl = TextEditingController(text: '08:00 AM');
    final endCtrl = TextEditingController(text: '08:45 AM');
    final subCtrl = TextEditingController();
    final teacherCtrl = TextEditingController();
    final roomCtrl = TextEditingController();
    String day = 'Monday';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Timetable Period'),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      value: day,
                      decoration: const InputDecoration(labelText: 'Day'),
                      items: _days
                          .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => day = v);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: classCtrl,
                      decoration: const InputDecoration(labelText: 'Class *'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: secCtrl,
                      decoration: const InputDecoration(labelText: 'Section *'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: periodCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Period Number *'),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: startCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Start Time *'),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: endCtrl,
                      decoration:
                          const InputDecoration(labelText: 'End Time *'),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: subCtrl,
                      decoration: const InputDecoration(labelText: 'Subject *'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: teacherCtrl,
                      decoration: const InputDecoration(labelText: 'Teacher *'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: roomCtrl,
                      decoration: const InputDecoration(labelText: 'Room No'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final ok = await controller.saveSlot(
                  TimetableSlotModel(
                    id: '',
                    className: classCtrl.text.trim(),
                    section: secCtrl.text.trim(),
                    dayOfWeek: day,
                    periodNumber: int.tryParse(periodCtrl.text.trim()) ?? 1,
                    startTime: startCtrl.text.trim(),
                    endTime: endCtrl.text.trim(),
                    subject: subCtrl.text.trim(),
                    teacherName: teacherCtrl.text.trim(),
                    roomNo: roomCtrl.text.trim(),
                  ),
                );
                if (ok && ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save Slot'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<TimetableController>()
        ? Get.find<TimetableController>()
        : Get.put(TimetableController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'Timetable',
            subtitle: 'Manage weekly class periods, teachers, and room allocations.',
            icon: Icons.schedule_outlined,
            onRefresh: controller.fetchTimetable,
            actionLabel: 'Add Period',
            onAction: () => _openForm(context, controller),
          ),
          const SizedBox(height: 16),
          Obx(() => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['All', ..._days]
                    .map((day) => ChoiceChip(
                          label: Text(day),
                          selected: controller.selectedDay.value == day,
                          onSelected: (_) => controller.selectedDay.value = day,
                        ))
                    .toList(),
              )),
          const SizedBox(height: 18),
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
            final list = controller.filteredSlots;
            if (list.isEmpty) {
              return const ErpEmptyState(
                icon: Icons.schedule_outlined,
                title: 'No timetable periods scheduled',
                subtitle: 'Click Add Period to create class schedule entries.',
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
                    DataColumn(label: Text('ACTION')),
                  ],
                  rows: list
                      .map((s) => DataRow(cells: [
                            DataCell(Text(s.dayOfWeek)),
                            DataCell(Text('P${s.periodNumber}')),
                            DataCell(Text('${s.startTime} - ${s.endTime}')),
                            DataCell(Text('${s.className} - ${s.section}')),
                            DataCell(Text(s.subject,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600))),
                            DataCell(Text(s.teacherName)),
                            DataCell(Text(s.roomNo.isEmpty ? '-' : s.roomNo)),
                            DataCell(IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.red),
                              onPressed: () => controller.deleteSlot(s.id),
                            )),
                          ]))
                      .toList(),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

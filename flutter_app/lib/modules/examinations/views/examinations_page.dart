import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/examinations_controller.dart';
import '../models/examination_model.dart';

class ExaminationsPage extends StatelessWidget {
  const ExaminationsPage({super.key});

  Future<void> _openCreateDialog(
    BuildContext context,
    ExaminationsController controller,
  ) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final classCtrl = TextEditingController(text: 'Class 10');
    final subCtrl = TextEditingController();
    final dateCtrl = TextEditingController(
        text: DateTime.now().toIso8601String().split('T').first);
    final maxCtrl = TextEditingController(text: '100');
    final passCtrl = TextEditingController(text: '33');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Schedule Examination'),
        content: SizedBox(
          width: 440,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Exam Name *'),
                  validator: (v) =>
                      (v == null || v.trim().length < 2) ? 'Required' : null,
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
                  controller: subCtrl,
                  decoration: const InputDecoration(labelText: 'Subject *'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: dateCtrl,
                  decoration: const InputDecoration(labelText: 'Exam Date *'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: maxCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Max Marks *'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: passCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Passing Marks *'),
                ),
              ],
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
              final ok = await controller.createExam({
                'examName': nameCtrl.text.trim(),
                'className': classCtrl.text.trim(),
                'subject': subCtrl.text.trim(),
                'examDate': dateCtrl.text.trim(),
                'maxMarks': int.tryParse(maxCtrl.text.trim()) ?? 100,
                'passingMarks': int.tryParse(passCtrl.text.trim()) ?? 33,
              });
              if (ok && ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Create Exam'),
          ),
        ],
      ),
    );
  }

  Future<void> _openMarksDialog(
    BuildContext context,
    ExaminationsController controller,
    ExaminationModel exam,
  ) async {
    final nameCtrl = TextEditingController();
    final admCtrl = TextEditingController();
    final marksCtrl = TextEditingController();
    final List<ExamResultEntry> list = List.of(exam.results);

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text('${exam.examName} — Marks (${exam.subject})'),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: nameCtrl,
                          decoration:
                              const InputDecoration(labelText: 'Student Name'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 110,
                        child: TextField(
                          controller: admCtrl,
                          decoration:
                              const InputDecoration(labelText: 'Adm No'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 90,
                        child: TextField(
                          controller: marksCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                              labelText: 'Marks / ${exam.maxMarks}'),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Add entry',
                        icon: const Icon(Icons.add_circle, color: Colors.blue),
                        onPressed: () {
                          final marks =
                              double.tryParse(marksCtrl.text.trim()) ?? -1;
                          if (nameCtrl.text.trim().isEmpty ||
                              admCtrl.text.trim().isEmpty ||
                              marks < 0 ||
                              marks > exam.maxMarks) {
                            return;
                          }
                          final passed = marks >= exam.passingMarks;
                          setState(() {
                            list.add(ExamResultEntry(
                              studentName: nameCtrl.text.trim(),
                              admissionNo: admCtrl.text.trim(),
                              marksObtained: marks,
                              grade: passed ? 'Pass' : 'Fail',
                            ));
                            nameCtrl.clear();
                            admCtrl.clear();
                            marksCtrl.clear();
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...list.map((r) => ListTile(
                        dense: true,
                        title: Text('${r.studentName} (${r.admissionNo})'),
                        trailing: Text(
                          '${r.marksObtained} / ${exam.maxMarks} • ${r.grade}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      )),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: list.isEmpty
                  ? null
                  : () async {
                      final ok = await controller.saveResults(exam.id, list);
                      if (ok && ctx.mounted) Navigator.pop(ctx);
                    },
              child: const Text('Save Results'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ExaminationsController>()
        ? Get.find<ExaminationsController>()
        : Get.put(ExaminationsController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'Examinations & Results',
            subtitle: 'Create exam schedules, record marks, and publish results.',
            icon: Icons.assignment_outlined,
            onRefresh: controller.fetchExaminations,
            actionLabel: 'Schedule Exam',
            onAction: () => _openCreateDialog(context, controller),
          ),
          const SizedBox(height: 18),
          Obx(() {
            if (controller.errorMessage.value.isNotEmpty) {
              return ErpErrorBanner(
                message: controller.errorMessage.value,
                onRetry: controller.fetchExaminations,
              );
            }
            if (controller.isLoading.value && controller.items.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                ),
              );
            }
            if (controller.items.isEmpty) {
              return const ErpEmptyState(
                icon: Icons.assignment_outlined,
                title: 'No examinations scheduled',
                subtitle: 'Click Schedule Exam to configure exams and enter marks.',
              );
            }

            return Card(
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('EXAM NAME')),
                    DataColumn(label: Text('CLASS')),
                    DataColumn(label: Text('SUBJECT')),
                    DataColumn(label: Text('DATE')),
                    DataColumn(label: Text('MARKS')),
                    DataColumn(label: Text('RESULTS')),
                    DataColumn(label: Text('ACTIONS')),
                  ],
                  rows: controller.items
                      .map((e) => DataRow(cells: [
                            DataCell(Text(e.examName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600))),
                            DataCell(Text(e.className)),
                            DataCell(Text(e.subject)),
                            DataCell(Text(e.examDate)),
                            DataCell(Text('${e.passingMarks}/${e.maxMarks}')),
                            DataCell(Text('${e.results.length} entries')),
                            DataCell(Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextButton(
                                  onPressed: () =>
                                      _openMarksDialog(context, controller, e),
                                  child: const Text('Marks'),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      color: Colors.red),
                                  onPressed: () => controller.deleteExam(e.id),
                                ),
                              ],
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

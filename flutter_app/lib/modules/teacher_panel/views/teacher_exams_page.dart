import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/examinations/models/examination_model.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/teacher_classes_controller.dart';
import '../controllers/teacher_exams_controller.dart';

class TeacherExamsPage extends StatelessWidget {
  const TeacherExamsPage({super.key});

  Future<void> _openMarksDialog(
    BuildContext context,
    TeacherExamsController controller,
    ExaminationModel exam,
  ) async {
    final clsCtrl = Get.isRegistered<TeacherClassesController>()
        ? Get.find<TeacherClassesController>()
        : Get.put(TeacherClassesController());

    final students = clsCtrl.students
        .where((s) => s.className == exam.className)
        .toList();

    final marksControllers = <String, TextEditingController>{};
    for (final s in students) {
      final existing = exam.results
          .where((r) => r.admissionNo == s.admissionNo)
          .firstOrNull;
      marksControllers[s.admissionNo] = TextEditingController(
        text: existing != null ? existing.marksObtained.toString() : '',
      );
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${exam.examName} • Enter Marks (Max ${exam.maxMarks})'),
        content: SizedBox(
          width: 500,
          child: students.isEmpty
              ? Text(
                  'No students enrolled in ${exam.className} yet.',
                )
              : SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: students.map((s) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Text(
                                '${s.name} (${s.admissionNo})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: TextField(
                                controller: marksControllers[s.admissionNo],
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Marks',
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          if (students.isNotEmpty)
            ElevatedButton(
              onPressed: () async {
                final results = <ExamResultEntry>[];
                for (final s in students) {
                  final raw = marksControllers[s.admissionNo]?.text.trim() ?? '';
                  final parsed = double.tryParse(raw);
                  if (parsed != null) {
                    results.add(
                      ExamResultEntry(
                        studentName: s.name,
                        admissionNo: s.admissionNo,
                        marksObtained: parsed.clamp(0, exam.maxMarks.toDouble()),
                        remarks: parsed >= exam.passingMarks ? 'Pass' : 'Fail',
                      ),
                    );
                  }
                }
                final ok = await controller.saveMarks(exam.id, results);
                if (ok && ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save Marks'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<TeacherExamsController>()
        ? Get.find<TeacherExamsController>()
        : Get.put(TeacherExamsController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'Exams & Marks',
            subtitle:
                'View scheduled school examinations and submit student marks.',
            icon: Icons.assignment_outlined,
            onRefresh: controller.fetchExams,
          ),
          const SizedBox(height: 18),
          Obx(() {
            if (controller.errorMessage.value.isNotEmpty) {
              return ErpErrorBanner(
                message: controller.errorMessage.value,
                onRetry: controller.fetchExams,
              );
            }
            if (controller.isLoading.value && controller.exams.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                ),
              );
            }
            if (controller.exams.isEmpty) {
              return const ErpEmptyState(
                icon: Icons.assignment_outlined,
                title: 'No examinations scheduled',
                subtitle:
                    'Examinations created by School Admin will appear here for grading.',
              );
            }

            return Card(
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('EXAM')),
                    DataColumn(label: Text('CLASS')),
                    DataColumn(label: Text('SUBJECT')),
                    DataColumn(label: Text('DATE')),
                    DataColumn(label: Text('MARKS')),
                    DataColumn(label: Text('GRADED')),
                    DataColumn(label: Text('ACTION')),
                  ],
                  rows: controller.exams.map((exam) {
                    return DataRow(
                      cells: [
                        DataCell(Text(
                          exam.examName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        )),
                        DataCell(Text(exam.className)),
                        DataCell(Text(exam.subject)),
                        DataCell(Text(exam.examDate)),
                        DataCell(
                          Text('${exam.passingMarks} / ${exam.maxMarks}'),
                        ),
                        DataCell(Text('${exam.results.length} students')),
                        DataCell(
                          ElevatedButton(
                            onPressed: () =>
                                _openMarksDialog(context, controller, exam),
                            child: const Text('Enter Marks'),
                          ),
                        ),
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

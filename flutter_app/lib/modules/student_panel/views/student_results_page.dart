import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/student_portal_controllers.dart';

class StudentResultsPage extends StatelessWidget {
  const StudentResultsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<StudentPortalResultsController>()
        ? Get.find<StudentPortalResultsController>()
        : Get.put(StudentPortalResultsController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'Exam Results',
            subtitle: 'Check scheduled assessments, marks obtained & pass status.',
            icon: Icons.assignment_turned_in_outlined,
            onRefresh: controller.fetchResults,
          ),
          const SizedBox(height: 18),
          Obx(() {
            if (controller.errorMessage.value.isNotEmpty) {
              return ErpErrorBanner(
                message: controller.errorMessage.value,
                onRetry: controller.fetchResults,
              );
            }
            if (controller.isLoading.value && controller.results.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                ),
              );
            }
            if (controller.results.isEmpty) {
              return const ErpEmptyState(
                icon: Icons.assignment_turned_in_outlined,
                title: 'No examinations published yet',
                subtitle: 'Your class exam schedule and marks will appear here.',
              );
            }

            return Card(
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('EXAM')),
                    DataColumn(label: Text('SUBJECT')),
                    DataColumn(label: Text('DATE')),
                    DataColumn(label: Text('SCORE')),
                    DataColumn(label: Text('RESULT')),
                  ],
                  rows: controller.results.map((r) {
                    final graded = r.marksObtained != null;
                    final passed = graded &&
                        (r.marksObtained! >= r.passingMarks ||
                            r.remarks.toLowerCase() == 'pass');
                    final scoreText = graded
                        ? '${r.marksObtained!.toStringAsFixed(0)} / ${r.maxMarks}'
                        : 'Pending (Max ${r.maxMarks})';
                    final color = !graded
                        ? Colors.orange
                        : (passed ? Colors.green : Colors.red);
                    return DataRow(
                      cells: [
                        DataCell(Text(
                          r.examName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        )),
                        DataCell(Text(r.subject)),
                        DataCell(Text(r.examDate)),
                        DataCell(Text(scoreText)),
                        DataCell(
                          ErpStatusPill(label: r.remarks, color: color),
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

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/student_controller.dart';
import 'student_admission_form.dart';
import 'widgets/student_data_table.dart';
import 'widgets/student_filters.dart';
import 'widgets/student_summary_cards.dart';

class StudentHome extends StatelessWidget {
  const StudentHome({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StudentController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'Student Management',
            subtitle: 'Manage student records, admissions and parent accounts.',
            icon: Icons.school_rounded,
            onRefresh: controller.fetchStudents,
            actionLabel: 'Add Student',
            onAction: () => Get.to(() => const StudentAdmissionForm()),
          ),
          const SizedBox(height: 22),
          const StudentSummaryCards(),
          const SizedBox(height: 20),
          Obx(() {
            if (controller.errorMessage.value.isNotEmpty) {
              return ErpErrorBanner(
                message: controller.errorMessage.value,
                onRetry: controller.fetchStudents,
              );
            }
            return const SizedBox.shrink();
          }),
          Obx(
            () => StudentFilters(
              onSearch: controller.search,
              onStatusChanged: controller.filterByStatus,
              selectedStatus: controller.selectedStatus.value,
            ),
          ),
          const SizedBox(height: 20),
          Obx(() {
            if (controller.isLoading.value && controller.students.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                ),
              );
            }
            return StudentDataTable(
              students: controller.filteredStudents,
            );
          }),
        ],
      ),
    );
  }
}

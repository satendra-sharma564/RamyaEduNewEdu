import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/student_controller.dart';
import 'student_admission_form.dart';
import 'widgets/student_summary_cards.dart';
import 'widgets/student_filters.dart';
import 'widgets/student_data_table.dart';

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
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Student Management',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text('Manage student records and admissions'),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Get.to(() => const StudentAdmissionForm());
                },
                icon: const Icon(Icons.add),
                label: const Text('Add Student'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const StudentSummaryCards(),
          const SizedBox(height: 20),
          Obx(
            () => StudentFilters(
              onSearch: controller.search,
              onStatusChanged: controller.filterByStatus,
              selectedStatus: controller.selectedStatus.value,
            ),
          ),
          const SizedBox(height: 20),
          Obx(
            () => StudentDataTable(
              students: controller.filteredStudents,
            ),
          ),
        ],
      ),
    );
  }
}

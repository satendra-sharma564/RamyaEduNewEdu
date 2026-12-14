import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/student_portal_controllers.dart';

class StudentAttendancePage extends StatelessWidget {
  const StudentAttendancePage({super.key});

  Color _statusColor(String status) {
    switch (status) {
      case 'Present':
        return Colors.green;
      case 'Late':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<StudentPortalAttendanceController>()
        ? Get.find<StudentPortalAttendanceController>()
        : Get.put(StudentPortalAttendanceController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'My Attendance',
            subtitle: 'View your daily classroom attendance history.',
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
            if (controller.isLoading.value && controller.records.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                ),
              );
            }
            if (controller.records.isEmpty) {
              return const ErpEmptyState(
                icon: Icons.fact_check_outlined,
                title: 'No attendance records yet',
                subtitle: 'Your daily attendance entries will appear here once marked.',
              );
            }

            return Card(
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('DATE')),
                    DataColumn(label: Text('CLASS')),
                    DataColumn(label: Text('SECTION')),
                    DataColumn(label: Text('STATUS')),
                  ],
                  rows: controller.records.map((r) {
                    return DataRow(
                      cells: [
                        DataCell(Text(
                          r.date,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        )),
                        DataCell(Text(r.className)),
                        DataCell(Text(r.section)),
                        DataCell(
                          ErpStatusPill(
                            label: r.status,
                            color: _statusColor(r.status),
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

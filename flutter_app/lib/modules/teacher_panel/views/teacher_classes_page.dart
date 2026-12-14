import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/teacher_classes_controller.dart';

class TeacherClassesPage extends StatelessWidget {
  const TeacherClassesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<TeacherClassesController>()
        ? Get.find<TeacherClassesController>()
        : Get.put(TeacherClassesController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'Classes & Students',
            subtitle:
                'View school classes, your assigned sections, and the student roster.',
            icon: Icons.class_outlined,
            onRefresh: controller.fetchData,
          ),
          const SizedBox(height: 18),
          Obx(() {
            if (controller.errorMessage.value.isNotEmpty) {
              return ErpErrorBanner(
                message: controller.errorMessage.value,
                onRetry: controller.fetchData,
              );
            }
            if (controller.isLoading.value && controller.classes.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                ),
              );
            }

            final classNames = <String>[
              'All',
              ...controller.classes.map((c) => c.className).toSet(),
            ];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (controller.classes.isNotEmpty) ...[
                  const Text(
                    'Classes Overview',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: controller.classes.map((c) {
                      return SizedBox(
                        width: 260,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${c.className} - ${c.section}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    if (c.assignedToMe)
                                      const ErpStatusPill(
                                        label: 'Assigned',
                                        color: Colors.green,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Class Teacher: ${c.classTeacherName.isEmpty ? "TBA" : c.classTeacherName}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                if (c.subjects.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    'Subjects: ${c.subjects.join(", ")}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 22),
                ],
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SizedBox(
                          width: 280,
                          child: TextField(
                            onChanged: (v) => controller.searchQuery.value = v,
                            decoration: const InputDecoration(
                              hintText: 'Search student or admission no...',
                              prefixIcon: Icon(Icons.search),
                            ),
                          ),
                        ),
                        DropdownButton<String>(
                          value: classNames.contains(
                                  controller.selectedClassFilter.value)
                              ? controller.selectedClassFilter.value
                              : 'All',
                          items: classNames
                              .map((c) => DropdownMenuItem(
                                    value: c,
                                    child: Text(c == 'All' ? 'All Classes' : c),
                                  ))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              controller.selectedClassFilter.value = v;
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (controller.filteredStudents.isEmpty)
                  const ErpEmptyState(
                    icon: Icons.groups_outlined,
                    title: 'No students found',
                    subtitle:
                        'Students enrolled in your school will appear here.',
                  )
                else
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text('ADM NO')),
                          DataColumn(label: Text('STUDENT NAME')),
                          DataColumn(label: Text('CLASS')),
                          DataColumn(label: Text('SECTION')),
                          DataColumn(label: Text('STATUS')),
                        ],
                        rows: controller.filteredStudents
                            .map((s) => DataRow(cells: [
                                  DataCell(Text(s.admissionNo)),
                                  DataCell(Text(
                                    s.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  )),
                                  DataCell(Text(s.className)),
                                  DataCell(Text(s.section)),
                                  DataCell(ErpStatusPill(
                                    label: s.status,
                                    color: s.status == 'Active'
                                        ? Colors.green
                                        : Colors.orange,
                                  )),
                                ]))
                            .toList(),
                      ),
                    ),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

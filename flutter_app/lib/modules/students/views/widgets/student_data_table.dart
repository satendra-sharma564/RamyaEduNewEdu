import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../models/student_model.dart';
import '../../controllers/student_controller.dart';
import '../student_details_screen.dart';
import '../student_admission_form.dart';

class StudentDataTable extends StatelessWidget {
  final List<StudentModel> students;

  const StudentDataTable({
    super.key,
    required this.students,
  });

  void _deleteStudent(StudentModel student) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Delete Student?'),
        content: Text(
          'Are you sure you want to delete ${student.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Get.find<StudentController>().deleteStudent(student.id);
              Get.back();

              Get.snackbar(
                'Success',
                'Student deleted successfully!',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            icon: const Icon(Icons.delete_outline),
            label: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _editStudent(StudentModel student) {
    Get.to(() => StudentAdmissionForm(student: student));
  }

  Widget _statusBadge(String status) {
    final isActive = status.toLowerCase() == 'active';
    final color = isActive ? Colors.green : Colors.orange;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _studentAvatar(StudentModel student) {
    return CircleAvatar(
      radius: 19,
      backgroundColor: Colors.blue.withOpacity(0.10),
      backgroundImage:
          student.photoBytes != null ? MemoryImage(student.photoBytes!) : null,
      child: student.photoBytes == null
          ? const Icon(
              Icons.person_outline,
              color: Colors.blue,
              size: 21,
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: Theme.of(context).dividerColor.withOpacity(0.5),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: students.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(40),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.people_outline,
                      size: 45,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No students found',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Try changing your search or filters.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowHeight: 55,
                dataRowMinHeight: 65,
                dataRowMaxHeight: 75,
                horizontalMargin: 20,
                columnSpacing: 28,
                headingRowColor: WidgetStateProperty.all(
                  Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
                columns: const [
                  DataColumn(
                    label: Text(
                      'ADMISSION NO.',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'STUDENT NAME',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'CLASS',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'PHONE',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'STATUS',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  DataColumn(
                    label: Text(
                      'ACTIONS',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
                rows: students.map((student) {
                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          student.admissionNo,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _studentAvatar(student),
                            const SizedBox(width: 10),
                            Text(
                              student.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      DataCell(
                        Text('${student.className} - ${student.section}'),
                      ),
                      DataCell(Text(student.phone)),
                      DataCell(_statusBadge(student.status)),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'View Student',
                              icon: const Icon(
                                Icons.visibility_outlined,
                                size: 20,
                              ),
                              onPressed: () {
                                Get.to(
                                  () => StudentDetailsScreen(
                                    student: student,
                                    isEditing: false,
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              tooltip: 'Edit Student',
                              icon: const Icon(
                                Icons.edit_outlined,
                                size: 20,
                                color: Colors.blue,
                              ),
                              onPressed: () => _editStudent(student),
                            ),
                            IconButton(
                              tooltip: 'Delete Student',
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 20,
                                color: Colors.red,
                              ),
                              onPressed: () => _deleteStudent(student),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
    );
  }
}

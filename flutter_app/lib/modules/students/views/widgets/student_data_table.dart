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

  void _deleteStudent(BuildContext context, StudentModel student) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Student?'),
        content: Text('Are you sure you want to delete ${student.name}?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.find<StudentController>().deleteStudent(student.id);
              Get.back();
              Get.snackbar(
                'Success',
                'Student deleted successfully!',
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _editStudent(StudentModel student) {
    Get.to(
      () => StudentAdmissionForm(
        student: student,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Admission No.')),
            DataColumn(label: Text('Student Name')),
            DataColumn(label: Text('Class')),
            DataColumn(label: Text('Phone')),
            DataColumn(label: Text('Status')),
            DataColumn(label: Text('Actions')),
          ],
          rows: students.map((student) {
            return DataRow(
              cells: [
                DataCell(Text(student.admissionNo)),
                DataCell(Text(student.name)),
                DataCell(
                  Text('${student.className} - ${student.section}'),
                ),
                DataCell(Text(student.phone)),
                DataCell(Text(student.status)),
                DataCell(
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'View',
                        icon: const Icon(Icons.visibility_outlined),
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
                        tooltip: 'Edit',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _editStudent(student),
                      ),
                      IconButton(
                        tooltip: 'Delete',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () {
                          _deleteStudent(context, student);
                        },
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

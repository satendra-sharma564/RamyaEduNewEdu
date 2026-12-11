import 'package:get/get.dart';
import '../models/student_model.dart';

class StudentController extends GetxController {
  final searchQuery = ''.obs;
  final selectedStatus = 'All'.obs;

  final students = <StudentModel>[
    const StudentModel(
      id: '1',
      name: 'Aarav Sharma',
      admissionNo: 'RE001',
      className: 'Class 10',
      section: 'A',
      phone: '9876543210',
      status: 'Active',
    ),
    const StudentModel(
      id: '2',
      name: 'Ananya Verma',
      admissionNo: 'RE002',
      className: 'Class 9',
      section: 'B',
      phone: '9876543211',
      status: 'Active',
    ),
    const StudentModel(
      id: '3',
      name: 'Rahul Singh',
      admissionNo: 'RE003',
      className: 'Class 8',
      section: 'A',
      phone: '9876543212',
      status: 'Inactive',
    ),
  ].obs;

  void addStudent(StudentModel student) {
    students.add(student);
  }

  void updateStudent(StudentModel updatedStudent) {
    final index = students.indexWhere(
      (student) => student.id == updatedStudent.id,
    );

    if (index != -1) students[index] = updatedStudent;
  }

  void search(String value) {
    searchQuery.value = value;
  }

  void filterByStatus(String status) {
    selectedStatus.value = status;
  }

  void deleteStudent(String id) {
    students.removeWhere((student) => student.id == id);
  }

  List<StudentModel> get filteredStudents {
    final query = searchQuery.value.toLowerCase().trim();

    return students.where((student) {
      final matchesSearch = student.name.toLowerCase().contains(query) ||
          student.admissionNo.toLowerCase().contains(query) ||
          student.fatherName.toLowerCase().contains(query) ||
          student.phone.toLowerCase().contains(query) ||
          student.className.toLowerCase().contains(query) ||
          student.section.toLowerCase().contains(query);

      final matchesStatus = selectedStatus.value == 'All' ||
          student.status.toLowerCase() == selectedStatus.value.toLowerCase();

      return matchesSearch && matchesStatus;
    }).toList();
  }
}

import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/dashboard/controllers/dashboard_controller.dart';
import '../models/student_model.dart';
import '../services/student_repository.dart';

class StudentController extends GetxController {
  StudentController({
    StudentRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  StudentRepository? _repository;
  final bool autoFetch;

  StudentRepository get repository => _repository ??= StudentRepository();

  final searchQuery = ''.obs;
  final selectedStatus = 'All'.obs;

  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final students = <StudentModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) {
      fetchStudents();
    }
  }

  Future<void> fetchStudents() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final list = await repository.fetchStudents();
      students.assignAll(list);
    } catch (error) {
      errorMessage.value = _cleanError(error);
    } finally {
      isLoading.value = false;
    }
  }

  Future<StudentModel> saveStudentRecord(
    StudentModel draft, {
    required bool isEdit,
    PlatformFile? photoFile,
    PlatformFile? certificateFile,
  }) async {
    var saved = isEdit
        ? await repository.updateStudent(draft)
        : await repository.createStudent(draft);

    if (photoFile != null) {
      saved = await repository.uploadDocument(
        studentId: saved.id,
        docType: 'photo',
        file: photoFile,
      );
    }

    if (certificateFile != null) {
      saved = await repository.uploadDocument(
        studentId: saved.id,
        docType: 'birth_certificate',
        file: certificateFile,
      );
    }

    final merged = saved.copyWith(
      photoBytes: photoFile?.bytes ?? draft.photoBytes,
      birthCertificateBytes:
          certificateFile?.bytes ?? draft.birthCertificateBytes,
    );

    if (isEdit) {
      updateStudentLocal(merged);
    } else {
      students.insert(0, merged);
    }

    DashboardController.refreshIfRegistered();
    return merged;
  }

  Future<StudentModel> loadStudentDocumentPreviews(StudentModel student) async {
    var hydrated = student;

    if (hydrated.photoBytes == null && hydrated.photoFileId.isNotEmpty) {
      try {
        final photo = await repository.fetchDocumentBytes(
          studentId: hydrated.id,
          docType: 'photo',
        );
        hydrated = hydrated.copyWith(photoBytes: photo);
      } catch (_) {}
    }

    if (hydrated.birthCertificateBytes == null &&
        hydrated.birthCertificateFileId.isNotEmpty) {
      try {
        final cert = await repository.fetchDocumentBytes(
          studentId: hydrated.id,
          docType: 'birth_certificate',
        );
        hydrated = hydrated.copyWith(birthCertificateBytes: cert);
      } catch (_) {}
    }

    updateStudentLocal(hydrated);
    return hydrated;
  }

  void addStudent(StudentModel student) {
    students.add(student);
  }

  void updateStudentLocal(StudentModel updatedStudent) {
    final index = students.indexWhere((s) => s.id == updatedStudent.id);
    if (index != -1) {
      students[index] = updatedStudent;
    }
  }

  void search(String value) {
    searchQuery.value = value;
  }

  void filterByStatus(String status) {
    selectedStatus.value = status;
  }

  Future<bool> deleteStudent(String id) async {
    try {
      await repository.deleteStudent(id);
      students.removeWhere((student) => student.id == id);
      DashboardController.refreshIfRegistered();
      return true;
    } catch (error) {
      Get.snackbar(
        'Delete Failed',
        _cleanError(error),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<bool> provisionStudentLogin({
    required String studentId,
    required String email,
    required String password,
  }) async {
    try {
      final updated = await repository.provisionLogin(
        studentId: studentId,
        email: email,
        password: password,
      );
      updateStudentLocal(updated);
      return true;
    } catch (error) {
      Get.snackbar(
        'Login Setup Failed',
        _cleanError(error),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<bool> provisionParentLogin({
    required String studentId,
    required String parentName,
    required String email,
    required String password,
  }) async {
    try {
      final updated = await repository.provisionParentLogin(
        studentId: studentId,
        parentName: parentName,
        email: email,
        password: password,
      );
      updateStudentLocal(updated);
      return true;
    } catch (error) {
      Get.snackbar(
        'Parent Login Failed',
        _cleanError(error),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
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

  String _cleanError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }
}

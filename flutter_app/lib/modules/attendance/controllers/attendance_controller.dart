import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/dashboard/controllers/dashboard_controller.dart';
import 'package:ramyaedu_app/modules/students/controllers/student_controller.dart';
import 'package:ramyaedu_app/services/api/school_admin_repository.dart';
import '../models/attendance_sheet_model.dart';

class AttendanceController extends GetxController {
  AttendanceController({
    SchoolAdminRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  SchoolAdminRepository? _repository;
  final bool autoFetch;

  SchoolAdminRepository get repository =>
      _repository ??= SchoolAdminRepository();

  final RxString selectedDate =
      DateTime.now().toIso8601String().split('T').first.obs;
  final RxString selectedClass = 'All'.obs;
  final RxString selectedSection = 'All'.obs;

  final RxMap<String, String> draftStatuses = <String, String>{}.obs;
  final RxList<AttendanceSheetModel> recentSheets =
      <AttendanceSheetModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) {
      fetchAttendance();
    }
  }

  Future<void> fetchAttendance() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      if (Get.isRegistered<StudentController>()) {
        final stuCtrl = Get.find<StudentController>();
        if (stuCtrl.students.isEmpty) {
          await stuCtrl.fetchStudents();
        }
      } else {
        await Get.put(StudentController()).fetchStudents();
      }

      final sheets = await repository.runGuarded<List<AttendanceSheetModel>>(
        (auth) => repository.api
            .getAttendance(auth, date: selectedDate.value),
        (data) => ((data['sheets'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) =>
                AttendanceSheetModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        'Unable to load attendance.',
      );
      recentSheets.assignAll(sheets);

      // Hydrate draft statuses from saved sheets for the selected date
      for (final sheet in sheets) {
        for (final rec in sheet.records) {
          draftStatuses[rec.studentId] = rec.status;
        }
      }
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  void setStatus(String studentId, String status) {
    draftStatuses[studentId] = status;
  }

  String statusFor(String studentId) => draftStatuses[studentId] ?? 'Present';

  Future<void> submitAttendance() async {
    if (isSubmitting.value) return;
    final stuCtrl = Get.find<StudentController>();
    final roster = stuCtrl.students.where((s) {
      final clsOk =
          selectedClass.value == 'All' || s.className == selectedClass.value;
      final secOk =
          selectedSection.value == 'All' || s.section == selectedSection.value;
      return clsOk && secOk;
    }).toList();

    if (roster.isEmpty) {
      Get.snackbar(
        'No Students',
        'Add students first before submitting attendance.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isSubmitting.value = true;
      final records = roster
          .map((s) => AttendanceEntry(
                studentId: s.id,
                studentName: s.name,
                admissionNo: s.admissionNo,
                status: statusFor(s.id),
              ).toPayload())
          .toList();

      await repository.runGuarded<void>(
        (auth) => repository.api.markAttendance(auth, {
          'date': selectedDate.value,
          'className': selectedClass.value == 'All'
              ? roster.first.className
              : selectedClass.value,
          'section': selectedSection.value == 'All'
              ? roster.first.section
              : selectedSection.value,
          'records': records,
        }),
        (_) {},
        'Unable to save attendance.',
      );

      Get.snackbar(
        'Attendance Saved',
        'Marked attendance for ${roster.length} students on ${selectedDate.value}.',
        snackPosition: SnackPosition.BOTTOM,
      );
      await fetchAttendance();
      DashboardController.refreshIfRegistered();
    } catch (e) {
      Get.snackbar(
        'Submit Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSubmitting.value = false;
    }
  }
}

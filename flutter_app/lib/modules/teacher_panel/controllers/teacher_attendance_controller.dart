import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/attendance/models/attendance_sheet_model.dart';
import 'package:ramyaedu_app/modules/teacher_panel/models/teacher_portal_models.dart';
import 'package:ramyaedu_app/modules/teacher_panel/services/teacher_repository.dart';
import 'teacher_classes_controller.dart';
import 'teacher_dashboard_controller.dart';

class TeacherAttendanceController extends GetxController {
  TeacherAttendanceController({
    TeacherRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  TeacherRepository? _repository;
  final bool autoFetch;

  TeacherRepository get repository => _repository ??= TeacherRepository();

  final RxString selectedDate =
      DateTime.now().toIso8601String().split('T').first.obs;
  final RxString selectedClass = 'All'.obs;
  final RxString selectedSection = 'All'.obs;
  final RxMap<String, String> draftStatuses = <String, String>{}.obs;
  final RxList<AttendanceSheetModel> sheets = <AttendanceSheetModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchAttendance();
  }

  List<TeacherStudentSummary> get studentRoster {
    final clsCtrl = Get.isRegistered<TeacherClassesController>()
        ? Get.find<TeacherClassesController>()
        : Get.put(TeacherClassesController(autoFetch: autoFetch));
    return clsCtrl.students.where((s) {
      final cOk =
          selectedClass.value == 'All' || s.className == selectedClass.value;
      final sOk =
          selectedSection.value == 'All' || s.section == selectedSection.value;
      return cOk && sOk;
    }).toList();
  }

  String statusFor(String studentId) => draftStatuses[studentId] ?? 'Present';

  void setStatus(String studentId, String status) {
    draftStatuses[studentId] = status;
  }

  Future<void> fetchAttendance() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final clsCtrl = Get.isRegistered<TeacherClassesController>()
          ? Get.find<TeacherClassesController>()
          : Get.put(TeacherClassesController(autoFetch: autoFetch));
      if (clsCtrl.students.isEmpty && autoFetch) {
        await clsCtrl.fetchData();
      }

      final list = await repository.runGuarded<List<AttendanceSheetModel>>(
        (auth) =>
            repository.api.getAttendance(auth, date: selectedDate.value),
        (data) => ((data['sheets'] as List?) ?? const [])
            .whereType<Map>()
            .map(
              (e) =>
                  AttendanceSheetModel.fromJson(Map<String, dynamic>.from(e)),
            )
            .toList(),
        'Unable to load attendance.',
      );
      sheets.assignAll(list);

      for (final sheet in list) {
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

  Future<void> submitAttendance() async {
    if (isSubmitting.value) return;
    final roster = studentRoster;
    if (roster.isEmpty) {
      Get.snackbar(
        'No Students',
        'No students match the selected class & section.',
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
        'Unable to mark attendance.',
      );

      Get.snackbar(
        'Attendance Saved',
        'Marked attendance for ${roster.length} students on ${selectedDate.value}.',
        snackPosition: SnackPosition.BOTTOM,
      );
      await fetchAttendance();
      TeacherDashboardController.refreshIfRegistered();
    } catch (e) {
      Get.snackbar(
        'Save Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSubmitting.value = false;
    }
  }
}

import 'package:get/get.dart';
import 'package:public_file_saver/public_file_saver.dart';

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

  // Tab: 0 = Daily Attendance & Review, 1 = Date-Wise History & Reports
  final RxInt activeTab = 0.obs;

  // Daily inspection / mark state
  final RxString selectedDate = _todayIso().obs;
  final RxString selectedClass = 'All'.obs;
  final RxString selectedSection = 'All'.obs;

  final RxMap<String, String> draftStatuses = <String, String>{}.obs;
  final RxSet<String> savedRecordKeys = <String>{}.obs;
  final RxList<AttendanceSheetModel> recentSheets =
      <AttendanceSheetModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isExporting = false.obs;
  final RxString errorMessage = ''.obs;

  // Date-wise search & history state
  final RxString historyStartDate = _daysAgoIso(30).obs;
  final RxString historyEndDate = _todayIso().obs;
  final RxString historyClass = 'All'.obs;
  final RxString historySection = 'All'.obs;
  final RxString historyQuery = ''.obs;
  final RxList<AttendanceSheetModel> historySheets =
      <AttendanceSheetModel>[].obs;
  final RxSet<String> expandedSheetIds = <String>{}.obs;
  final RxBool isLoadingHistory = false.obs;
  final RxString historyError = ''.obs;

  static String _todayIso() => _fmtDate(DateTime.now());
  static String _daysAgoIso(int days) =>
      _fmtDate(DateTime.now().subtract(Duration(days: days)));

  static String _fmtDate(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) {
      fetchAttendance();
      fetchDateWiseHistory();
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

      final sheets = await repository.getAttendanceSheets(
        date: selectedDate.value,
      );
      recentSheets.assignAll(sheets);

      draftStatuses.clear();
      savedRecordKeys.clear();
      for (final sheet in sheets) {
        for (final rec in sheet.records) {
          if (rec.studentId.isNotEmpty) {
            draftStatuses[rec.studentId] = rec.status;
            savedRecordKeys.add(rec.studentId);
          }
          final admKey = _admKey(rec.admissionNo);
          if (admKey.isNotEmpty) {
            draftStatuses[admKey] = rec.status;
            savedRecordKeys.add(admKey);
          }
        }
      }
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchDateWiseHistory() async {
    try {
      isLoadingHistory.value = true;
      historyError.value = '';
      final list = await repository.getAttendanceSheets(
        startDate: historyStartDate.value,
        endDate: historyEndDate.value,
        className: historyClass.value,
        section: historySection.value,
      );
      historySheets.assignAll(list);
    } catch (e) {
      historyError.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoadingHistory.value = false;
    }
  }

  static String _admKey(String admissionNo) =>
      admissionNo.trim().isEmpty ? '' : 'adm:${admissionNo.trim().toLowerCase()}';

  bool isSavedForStudent(String studentId, String admissionNo) {
    return savedRecordKeys.contains(studentId) ||
        savedRecordKeys.contains(_admKey(admissionNo));
  }

  void setStatus(String studentId, String status, {String admissionNo = ''}) {
    draftStatuses[studentId] = status;
    final ak = _admKey(admissionNo);
    if (ak.isNotEmpty) {
      draftStatuses[ak] = status;
    }
  }

  String statusFor(String studentId, {String admissionNo = ''}) {
    if (draftStatuses.containsKey(studentId)) {
      return draftStatuses[studentId]!;
    }
    final ak = _admKey(admissionNo);
    if (ak.isNotEmpty && draftStatuses.containsKey(ak)) {
      return draftStatuses[ak]!;
    }
    return 'Present';
  }

  List<AttendanceSheetModel> get matchingSheetsForSelectedFilter {
    return recentSheets.where((s) {
      final clsOk = selectedClass.value == 'All' ||
          s.className.trim().toLowerCase() ==
              selectedClass.value.trim().toLowerCase();
      final secOk = selectedSection.value == 'All' ||
          s.section.trim().toLowerCase() ==
              selectedSection.value.trim().toLowerCase();
      return clsOk && secOk;
    }).toList();
  }

  List<AttendanceSheetModel> get filteredHistorySheets {
    final q = historyQuery.value.trim().toLowerCase();
    if (q.isEmpty) return historySheets;
    return historySheets.where((s) {
      if (s.date.toLowerCase().contains(q) ||
          s.className.toLowerCase().contains(q) ||
          s.section.toLowerCase().contains(q) ||
          s.markedByDisplay.toLowerCase().contains(q)) {
        return true;
      }
      return s.records.any(
        (r) =>
            r.studentName.toLowerCase().contains(q) ||
            r.admissionNo.toLowerCase().contains(q),
      );
    }).toList();
  }

  void toggleExpandedSheet(String sheetId) {
    if (expandedSheetIds.contains(sheetId)) {
      expandedSheetIds.remove(sheetId);
    } else {
      expandedSheetIds.add(sheetId);
    }
  }

  Future<void> openSavedSheet(AttendanceSheetModel sheet) async {
    selectedDate.value = sheet.date;
    selectedClass.value =
        sheet.className.isNotEmpty ? sheet.className : 'All';
    selectedSection.value =
        sheet.section.isNotEmpty ? sheet.section : 'All';
    activeTab.value = 0;
    await fetchAttendance();
  }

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
      // Group by (className, section) so mixed "All Classes" submits stay clean per sheet.
      final grouped = <String, List<dynamic>>{};
      for (final s in roster) {
        final key = '${s.className}|||${s.section}';
        grouped.putIfAbsent(key, () => []).add(s);
      }

      for (final group in grouped.values) {
        final first = group.first;
        final records = group
            .map(
              (s) => AttendanceEntry(
                studentId: s.id,
                studentName: s.name,
                admissionNo: s.admissionNo,
                status: statusFor(s.id, admissionNo: s.admissionNo),
              ).toPayload(),
            )
            .toList();

        await repository.runGuarded<void>(
          (auth) => repository.api.markAttendance(auth, {
            'date': selectedDate.value,
            'className': first.className,
            'section': first.section,
            'records': records,
          }),
          (_) {},
          'Unable to save attendance.',
        );
      }

      Get.snackbar(
        'Attendance Saved',
        'Marked attendance for ${roster.length} students on ${selectedDate.value}.',
        snackPosition: SnackPosition.BOTTOM,
      );
      await fetchAttendance();
      await fetchDateWiseHistory();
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

  Future<void> downloadReport({
    bool dateRangeMode = false,
    AttendanceSheetModel? singleSheet,
  }) async {
    if (isExporting.value) return;
    try {
      isExporting.value = true;

      if (singleSheet != null) {
        final bytes = AttendanceSheetModel.buildCsvBytes([singleSheet]);
        final name =
            'attendance_${singleSheet.date}_${singleSheet.className}_${singleSheet.section}.csv'
                .replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
        await PublicFileSaver().save(
          bytes: bytes,
          fileName: name,
          mimeType: 'text/csv',
        );
        Get.snackbar(
          'Report Downloaded',
          '$name saved cleanly.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      final bytes = await repository.downloadAttendanceReportBytes(
        date: dateRangeMode ? null : selectedDate.value,
        startDate: dateRangeMode ? historyStartDate.value : null,
        endDate: dateRangeMode ? historyEndDate.value : null,
        className: dateRangeMode ? historyClass.value : selectedClass.value,
        section:
            dateRangeMode ? historySection.value : selectedSection.value,
      );

      final fileLabel = dateRangeMode
          ? '${historyStartDate.value}_to_${historyEndDate.value}'
          : selectedDate.value;
      final fileName =
          'attendance_report_$fileLabel.csv'.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');

      await PublicFileSaver().save(
        bytes: bytes,
        fileName: fileName,
        mimeType: 'text/csv',
      );
      Get.snackbar(
        'Report Downloaded',
        '$fileName saved cleanly.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      // Fallback to local CSV generation if sheets are already loaded.
      final fallbackSheets =
          dateRangeMode ? filteredHistorySheets : matchingSheetsForSelectedFilter;
      if (fallbackSheets.isNotEmpty) {
        final bytes = AttendanceSheetModel.buildCsvBytes(fallbackSheets);
        final fileName =
            'attendance_report_${dateRangeMode ? historyStartDate.value : selectedDate.value}.csv';
        await PublicFileSaver().save(
          bytes: bytes,
          fileName: fileName,
          mimeType: 'text/csv',
        );
        Get.snackbar(
          'Report Downloaded',
          '$fileName saved from loaded sheets.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
      Get.snackbar(
        'Download Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isExporting.value = false;
    }
  }
}

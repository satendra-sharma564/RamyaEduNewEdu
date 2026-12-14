import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/fees/models/fee_invoice_model.dart';
import 'package:ramyaedu_app/modules/student_panel/models/student_portal_models.dart';
import 'package:ramyaedu_app/modules/student_panel/services/student_portal_repository.dart';
import 'package:ramyaedu_app/modules/timetable/models/timetable_slot_model.dart';

class StudentPortalDashboardController extends GetxController {
  StudentPortalDashboardController({
    StudentPortalRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  StudentPortalRepository? _repository;
  final bool autoFetch;

  StudentPortalRepository get repository =>
      _repository ??= StudentPortalRepository();

  final Rx<StudentPortalDashboardModel> dashboard =
      const StudentPortalDashboardModel().obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchDashboard();
  }

  static void refreshIfRegistered() {
    if (Get.isRegistered<StudentPortalDashboardController>()) {
      final ctrl = Get.find<StudentPortalDashboardController>();
      if (ctrl.autoFetch) ctrl.fetchDashboard();
    }
  }

  Future<void> fetchDashboard() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final parsed = await repository.runGuarded<StudentPortalDashboardModel>(
        (auth) => repository.api.getDashboard(auth),
        (data) => StudentPortalDashboardModel.fromJson(
          Map<String, dynamic>.from((data['dashboard'] as Map?) ?? {}),
        ),
        'Unable to load student dashboard.',
      );
      dashboard.value = parsed;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }
}

class StudentPortalAttendanceController extends GetxController {
  StudentPortalAttendanceController({
    StudentPortalRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  StudentPortalRepository? _repository;
  final bool autoFetch;

  StudentPortalRepository get repository =>
      _repository ??= StudentPortalRepository();

  final RxList<StudentAttendanceEntryModel> records =
      <StudentAttendanceEntryModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchAttendance();
  }

  Future<void> fetchAttendance() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final list =
          await repository.runGuarded<List<StudentAttendanceEntryModel>>(
        (auth) => repository.api.getAttendance(auth),
        (data) => ((data['records'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => StudentAttendanceEntryModel.fromJson(
                Map<String, dynamic>.from(e)))
            .toList(),
        'Unable to load attendance.',
      );
      records.assignAll(list);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }
}

class StudentPortalFeesController extends GetxController {
  StudentPortalFeesController({
    StudentPortalRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  StudentPortalRepository? _repository;
  final bool autoFetch;

  StudentPortalRepository get repository =>
      _repository ??= StudentPortalRepository();

  final RxList<FeeInvoiceModel> fees = <FeeInvoiceModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchFees();
  }

  Future<void> fetchFees() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final list = await repository.runGuarded<List<FeeInvoiceModel>>(
        (auth) => repository.api.getFees(auth),
        (data) => ((data['fees'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => FeeInvoiceModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        'Unable to load fee invoices.',
      );
      fees.assignAll(list);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }
}

class StudentPortalResultsController extends GetxController {
  StudentPortalResultsController({
    StudentPortalRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  StudentPortalRepository? _repository;
  final bool autoFetch;

  StudentPortalRepository get repository =>
      _repository ??= StudentPortalRepository();

  final RxList<StudentExamResultModel> results = <StudentExamResultModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchResults();
  }

  Future<void> fetchResults() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final list = await repository.runGuarded<List<StudentExamResultModel>>(
        (auth) => repository.api.getResults(auth),
        (data) => ((data['results'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) =>
                StudentExamResultModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        'Unable to load exam results.',
      );
      results.assignAll(list);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }
}

class StudentPortalTimetableController extends GetxController {
  StudentPortalTimetableController({
    StudentPortalRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  StudentPortalRepository? _repository;
  final bool autoFetch;

  StudentPortalRepository get repository =>
      _repository ??= StudentPortalRepository();

  final RxList<TimetableSlotModel> slots = <TimetableSlotModel>[].obs;
  final RxString selectedDay = 'All'.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchTimetable();
  }

  List<TimetableSlotModel> get filteredSlots => selectedDay.value == 'All'
      ? slots
      : slots.where((s) => s.dayOfWeek == selectedDay.value).toList();

  Future<void> fetchTimetable() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final list = await repository.runGuarded<List<TimetableSlotModel>>(
        (auth) => repository.api.getTimetable(auth),
        (data) => ((data['slots'] as List?) ?? const [])
            .whereType<Map>()
            .map(
              (e) => TimetableSlotModel.fromJson(Map<String, dynamic>.from(e)),
            )
            .toList(),
        'Unable to load timetable.',
      );
      slots.assignAll(list);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }
}

class StudentPortalNoticesController extends GetxController {
  StudentPortalNoticesController({
    StudentPortalRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  StudentPortalRepository? _repository;
  final bool autoFetch;

  StudentPortalRepository get repository =>
      _repository ??= StudentPortalRepository();

  final RxList<StudentPortalNoticeItem> notices =
      <StudentPortalNoticeItem>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchNotices();
  }

  Future<void> fetchNotices() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final list = await repository.runGuarded<List<StudentPortalNoticeItem>>(
        (auth) => repository.api.getNotices(auth),
        (data) => ((data['notices'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => StudentPortalNoticeItem.fromJson(
                Map<String, dynamic>.from(e)))
            .toList(),
        'Unable to load notices.',
      );
      notices.assignAll(list);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }
}

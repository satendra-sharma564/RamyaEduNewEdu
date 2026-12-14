import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/fees/models/fee_invoice_model.dart';
import 'package:ramyaedu_app/modules/parent_panel/models/parent_portal_models.dart';
import 'package:ramyaedu_app/modules/parent_panel/services/parent_portal_repository.dart';
import 'package:ramyaedu_app/modules/student_panel/models/student_portal_models.dart';

class ParentPortalDashboardController extends GetxController {
  ParentPortalDashboardController({
    ParentPortalRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  ParentPortalRepository? _repository;
  final bool autoFetch;

  ParentPortalRepository get repository =>
      _repository ??= ParentPortalRepository();

  final Rx<ParentPortalDashboardModel> dashboard =
      const ParentPortalDashboardModel().obs;
  final RxString selectedChildId = ''.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchDashboard();
  }

  static void refreshIfRegistered() {
    if (Get.isRegistered<ParentPortalDashboardController>()) {
      final ctrl = Get.find<ParentPortalDashboardController>();
      if (ctrl.autoFetch) ctrl.fetchDashboard();
    }
  }

  String? get activeChildQuery =>
      selectedChildId.value.isEmpty ? null : selectedChildId.value;

  Future<void> selectChild(String studentId) async {
    selectedChildId.value = studentId;
    await fetchDashboard();
    if (Get.isRegistered<ParentPortalAttendanceController>()) {
      final c = Get.find<ParentPortalAttendanceController>();
      if (c.autoFetch) await c.fetchAttendance();
    }
    if (Get.isRegistered<ParentPortalFeesController>()) {
      final c = Get.find<ParentPortalFeesController>();
      if (c.autoFetch) await c.fetchFees();
    }
    if (Get.isRegistered<ParentPortalResultsController>()) {
      final c = Get.find<ParentPortalResultsController>();
      if (c.autoFetch) await c.fetchResults();
    }
    if (Get.isRegistered<ParentPortalNoticesController>()) {
      final c = Get.find<ParentPortalNoticesController>();
      if (c.autoFetch) await c.fetchNotices();
    }
  }

  Future<void> fetchDashboard() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final parsed = await repository.runGuarded<ParentPortalDashboardModel>(
        (auth) => repository.api.getDashboard(
          auth,
          studentId: activeChildQuery,
        ),
        (data) => ParentPortalDashboardModel.fromJson(
          Map<String, dynamic>.from((data['dashboard'] as Map?) ?? {}),
        ),
        'Unable to load parent dashboard.',
      );
      dashboard.value = parsed;
      if (selectedChildId.value.isEmpty && parsed.selectedChild != null) {
        selectedChildId.value = parsed.selectedChild!.studentId;
      }
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }
}

class ParentPortalAttendanceController extends GetxController {
  ParentPortalAttendanceController({
    ParentPortalRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  ParentPortalRepository? _repository;
  final bool autoFetch;

  ParentPortalRepository get repository =>
      _repository ??= ParentPortalRepository();

  final RxList<StudentAttendanceEntryModel> records =
      <StudentAttendanceEntryModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchAttendance();
  }

  String? get _childId => Get.isRegistered<ParentPortalDashboardController>()
      ? Get.find<ParentPortalDashboardController>().activeChildQuery
      : null;

  Future<void> fetchAttendance() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final list =
          await repository.runGuarded<List<StudentAttendanceEntryModel>>(
        (auth) => repository.api.getAttendance(auth, studentId: _childId),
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

class ParentPortalFeesController extends GetxController {
  ParentPortalFeesController({
    ParentPortalRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  ParentPortalRepository? _repository;
  final bool autoFetch;

  ParentPortalRepository get repository =>
      _repository ??= ParentPortalRepository();

  final RxList<FeeInvoiceModel> fees = <FeeInvoiceModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchFees();
  }

  String? get _childId => Get.isRegistered<ParentPortalDashboardController>()
      ? Get.find<ParentPortalDashboardController>().activeChildQuery
      : null;

  Future<void> fetchFees() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final list = await repository.runGuarded<List<FeeInvoiceModel>>(
        (auth) => repository.api.getFees(auth, studentId: _childId),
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

class ParentPortalResultsController extends GetxController {
  ParentPortalResultsController({
    ParentPortalRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  ParentPortalRepository? _repository;
  final bool autoFetch;

  ParentPortalRepository get repository =>
      _repository ??= ParentPortalRepository();

  final RxList<StudentExamResultModel> results = <StudentExamResultModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchResults();
  }

  String? get _childId => Get.isRegistered<ParentPortalDashboardController>()
      ? Get.find<ParentPortalDashboardController>().activeChildQuery
      : null;

  Future<void> fetchResults() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final list = await repository.runGuarded<List<StudentExamResultModel>>(
        (auth) => repository.api.getResults(auth, studentId: _childId),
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

class ParentPortalNoticesController extends GetxController {
  ParentPortalNoticesController({
    ParentPortalRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  ParentPortalRepository? _repository;
  final bool autoFetch;

  ParentPortalRepository get repository =>
      _repository ??= ParentPortalRepository();

  final RxList<StudentPortalNoticeItem> notices =
      <StudentPortalNoticeItem>[].obs;
  final RxList<ParentCommunicationItem> communications =
      <ParentCommunicationItem>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchNotices();
  }

  String? get _childId => Get.isRegistered<ParentPortalDashboardController>()
      ? Get.find<ParentPortalDashboardController>().activeChildQuery
      : null;

  Future<void> fetchNotices() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      await repository.runGuarded<void>(
        (auth) => repository.api.getNoticesAndUpdates(auth, studentId: _childId),
        (data) {
          final nList = ((data['notices'] as List?) ?? const [])
              .whereType<Map>()
              .map((e) => StudentPortalNoticeItem.fromJson(
                  Map<String, dynamic>.from(e)))
              .toList();
          final cList = ((data['communications'] as List?) ?? const [])
              .whereType<Map>()
              .map((e) => ParentCommunicationItem.fromJson(
                  Map<String, dynamic>.from(e)))
              .toList();
          notices.assignAll(nList);
          communications.assignAll(cList);
        },
        'Unable to load notices & updates.',
      );
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }
}

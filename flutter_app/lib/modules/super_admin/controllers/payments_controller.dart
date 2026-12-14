import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/super_admin/controllers/super_admin_dashboard_controller.dart';
import 'package:ramyaedu_app/modules/super_admin/models/payment_record_model.dart';
import 'package:ramyaedu_app/modules/super_admin/services/super_admin_repository.dart';

class PaymentsController extends GetxController {
  PaymentsController({
    SuperAdminRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  SuperAdminRepository? _repository;
  final bool autoFetch;

  SuperAdminRepository get repository =>
      _repository ??= SuperAdminRepository();

  final RxList<PaymentRecordModel> items = <PaymentRecordModel>[].obs;
  final RxString statusFilter = 'All'.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchPayments();
  }

  List<PaymentRecordModel> get filteredItems => statusFilter.value == 'All'
      ? items
      : items.where((p) => p.status == statusFilter.value).toList();

  double get totalPaid => items
      .where((p) => p.status == 'Paid')
      .fold(0, (sum, p) => sum + p.amount);

  double get totalPending => items
      .where((p) => p.status == 'Pending')
      .fold(0, (sum, p) => sum + p.amount);

  Future<void> fetchPayments() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final list = await repository.runGuarded<List<PaymentRecordModel>>(
        (auth) => repository.api.getPayments(auth),
        (data) => ((data['payments'] as List?) ?? const [])
            .whereType<Map>()
            .map(
              (e) => PaymentRecordModel.fromJson(Map<String, dynamic>.from(e)),
            )
            .toList(),
        'Unable to load payment records.',
      );
      items.assignAll(list);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> recordPayment(Map<String, dynamic> payload) async {
    try {
      final created = await repository.runGuarded<PaymentRecordModel>(
        (auth) => repository.api.recordPayment(auth, payload),
        (data) => PaymentRecordModel.fromJson(
          Map<String, dynamic>.from((data['payment'] as Map?) ?? {}),
        ),
        'Unable to save payment.',
      );
      items.insert(0, created);
      SuperAdminDashboardController.refreshIfRegistered();
      return true;
    } catch (e) {
      Get.snackbar(
        'Save Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<void> updateStatus(String id, String status) async {
    try {
      final updated = await repository.runGuarded<PaymentRecordModel>(
        (auth) =>
            repository.api.updatePaymentStatus(auth, id, {'status': status}),
        (data) => PaymentRecordModel.fromJson(
          Map<String, dynamic>.from((data['payment'] as Map?) ?? {}),
        ),
        'Unable to update payment.',
      );
      final idx = items.indexWhere((p) => p.id == id);
      if (idx != -1) items[idx] = updated;
      SuperAdminDashboardController.refreshIfRegistered();
    } catch (e) {
      Get.snackbar(
        'Update Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> deletePayment(String id) async {
    try {
      await repository.runGuarded<void>(
        (auth) => repository.api.deletePayment(auth, id),
        (_) {},
        'Unable to delete payment.',
      );
      items.removeWhere((p) => p.id == id);
      SuperAdminDashboardController.refreshIfRegistered();
    } catch (e) {
      Get.snackbar(
        'Delete Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}

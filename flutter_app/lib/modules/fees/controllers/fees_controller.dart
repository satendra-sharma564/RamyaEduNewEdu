import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/dashboard/controllers/dashboard_controller.dart';
import 'package:ramyaedu_app/services/api/school_admin_repository.dart';
import '../models/fee_invoice_model.dart';

class FeesController extends GetxController {
  FeesController({
    SchoolAdminRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  SchoolAdminRepository? _repository;
  final bool autoFetch;

  SchoolAdminRepository get repository =>
      _repository ??= SchoolAdminRepository();

  final RxList<FeeInvoiceModel> items = <FeeInvoiceModel>[].obs;
  final RxString statusFilter = 'All'.obs;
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
        'Unable to load fee records.',
      );
      items.assignAll(list);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> createFee(Map<String, dynamic> payload) async {
    try {
      final created = await repository.runGuarded<FeeInvoiceModel>(
        (auth) => repository.api.createFee(auth, payload),
        (data) => FeeInvoiceModel.fromJson(
          Map<String, dynamic>.from((data['fee'] as Map?) ?? {}),
        ),
        'Unable to create fee invoice.',
      );
      items.insert(0, created);
      DashboardController.refreshIfRegistered();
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

  Future<bool> collectPayment(
    String feeId,
    double amountPaid,
    String method,
  ) async {
    try {
      final updated = await repository.runGuarded<FeeInvoiceModel>(
        (auth) => repository.api.collectFeePayment(auth, feeId, {
          'amountPaid': amountPaid,
          'paymentMethod': method,
        }),
        (data) => FeeInvoiceModel.fromJson(
          Map<String, dynamic>.from((data['fee'] as Map?) ?? {}),
        ),
        'Unable to record payment.',
      );
      final idx = items.indexWhere((f) => f.id == updated.id);
      if (idx != -1) items[idx] = updated;
      DashboardController.refreshIfRegistered();
      return true;
    } catch (e) {
      Get.snackbar(
        'Payment Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<void> deleteFee(String id) async {
    try {
      await repository.runGuarded<void>(
        (auth) => repository.api.deleteFee(auth, id),
        (_) {},
        'Unable to delete invoice.',
      );
      items.removeWhere((f) => f.id == id);
      DashboardController.refreshIfRegistered();
    } catch (e) {
      Get.snackbar(
        'Delete Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  List<FeeInvoiceModel> get filteredItems => statusFilter.value == 'All'
      ? items
      : items.where((f) => f.status == statusFilter.value).toList();

  double get totalCollected => items.fold(0, (sum, f) => sum + f.paidAmount);
  double get totalPending => items.fold(0, (sum, f) => sum + f.balance);
}

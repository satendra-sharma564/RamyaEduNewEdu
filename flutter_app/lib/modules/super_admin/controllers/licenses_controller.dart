import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/super_admin/controllers/super_admin_dashboard_controller.dart';
import 'package:ramyaedu_app/modules/super_admin/models/license_item_model.dart';
import 'package:ramyaedu_app/modules/super_admin/services/super_admin_repository.dart';

class LicensesController extends GetxController {
  LicensesController({
    SuperAdminRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  SuperAdminRepository? _repository;
  final bool autoFetch;

  SuperAdminRepository get repository =>
      _repository ??= SuperAdminRepository();

  final RxList<LicenseItemModel> items = <LicenseItemModel>[].obs;
  final RxString statusFilter = 'All'.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchLicenses();
  }

  List<LicenseItemModel> get filteredItems => statusFilter.value == 'All'
      ? items
      : items.where((l) => l.status == statusFilter.value).toList();

  Future<void> fetchLicenses() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final list = await repository.runGuarded<List<LicenseItemModel>>(
        (auth) => repository.api.getLicenses(auth),
        (data) => ((data['licenses'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => LicenseItemModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        'Unable to load licenses.',
      );
      items.assignAll(list);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> issueLicense(Map<String, dynamic> payload) async {
    try {
      final created = await repository.runGuarded<LicenseItemModel>(
        (auth) => repository.api.issueLicense(auth, payload),
        (data) => LicenseItemModel.fromJson(
          Map<String, dynamic>.from((data['license'] as Map?) ?? {}),
        ),
        'Unable to issue license.',
      );
      items.insert(0, created);
      SuperAdminDashboardController.refreshIfRegistered();
      return true;
    } catch (e) {
      Get.snackbar(
        'Issue Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<void> updateStatus(String id, String status) async {
    try {
      final updated = await repository.runGuarded<LicenseItemModel>(
        (auth) =>
            repository.api.updateLicenseStatus(auth, id, {'status': status}),
        (data) => LicenseItemModel.fromJson(
          Map<String, dynamic>.from((data['license'] as Map?) ?? {}),
        ),
        'Unable to update license.',
      );
      final idx = items.indexWhere((l) => l.id == id);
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

  Future<void> deleteLicense(String id) async {
    try {
      await repository.runGuarded<void>(
        (auth) => repository.api.deleteLicense(auth, id),
        (_) {},
        'Unable to delete license.',
      );
      items.removeWhere((l) => l.id == id);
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

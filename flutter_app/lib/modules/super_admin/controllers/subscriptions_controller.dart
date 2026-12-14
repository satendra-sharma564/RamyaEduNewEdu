import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/super_admin/controllers/super_admin_dashboard_controller.dart';
import 'package:ramyaedu_app/modules/super_admin/models/subscription_item_model.dart';
import 'package:ramyaedu_app/modules/super_admin/services/super_admin_repository.dart';

class SubscriptionsController extends GetxController {
  SubscriptionsController({
    SuperAdminRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  SuperAdminRepository? _repository;
  final bool autoFetch;

  SuperAdminRepository get repository =>
      _repository ??= SuperAdminRepository();

  final RxList<SubscriptionItemModel> items = <SubscriptionItemModel>[].obs;
  final RxString statusFilter = 'All'.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchSubscriptions();
  }

  List<SubscriptionItemModel> get filteredItems => statusFilter.value == 'All'
      ? items
      : items.where((s) => s.status == statusFilter.value).toList();

  Future<void> fetchSubscriptions() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final list = await repository.runGuarded<List<SubscriptionItemModel>>(
        (auth) => repository.api.getSubscriptions(auth),
        (data) => ((data['subscriptions'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) =>
                SubscriptionItemModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        'Unable to load subscriptions.',
      );
      items.assignAll(list);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> createSubscription(Map<String, dynamic> payload) async {
    try {
      final created = await repository.runGuarded<SubscriptionItemModel>(
        (auth) => repository.api.createSubscription(auth, payload),
        (data) => SubscriptionItemModel.fromJson(
          Map<String, dynamic>.from((data['subscription'] as Map?) ?? {}),
        ),
        'Unable to save subscription.',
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
      final updated = await repository.runGuarded<SubscriptionItemModel>(
        (auth) =>
            repository.api.updateSubscriptionStatus(auth, id, {'status': status}),
        (data) => SubscriptionItemModel.fromJson(
          Map<String, dynamic>.from((data['subscription'] as Map?) ?? {}),
        ),
        'Unable to update subscription.',
      );
      final idx = items.indexWhere((s) => s.id == id);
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

  Future<void> deleteSubscription(String id) async {
    try {
      await repository.runGuarded<void>(
        (auth) => repository.api.deleteSubscription(auth, id),
        (_) {},
        'Unable to delete subscription.',
      );
      items.removeWhere((s) => s.id == id);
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

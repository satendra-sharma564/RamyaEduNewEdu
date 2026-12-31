import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/modules/super_admin/bindings/schools/schools_binding.dart';
import 'package:ramyaedu_app/modules/super_admin/controllers/schools/schools_controller.dart';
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
  final RxString searchQuery = ''.obs;
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) {
      ensureSchoolsLoaded();
      fetchSubscriptions();
    }
  }

  void ensureSchoolsLoaded() {
    if (!Get.isRegistered<SchoolsController>()) {
      SchoolsBinding().dependencies();
    }
    final schoolsCtrl = Get.find<SchoolsController>();
    if (schoolsCtrl.schools.isEmpty && !schoolsCtrl.isLoading.value) {
      schoolsCtrl.fetchSchools();
    }
  }

  List<SubscriptionItemModel> get filteredItems {
    final q = searchQuery.value.trim().toLowerCase();
    return items.where((s) {
      final f = statusFilter.value;
      final statusOk = f == 'All'
          ? true
          : f == 'Expiring Soon'
              ? s.isExpiringSoon
              : s.status == f;
      if (!statusOk) return false;
      if (q.isEmpty) return true;
      return s.schoolName.toLowerCase().contains(q) ||
          s.schoolId.toLowerCase().contains(q) ||
          s.planName.toLowerCase().contains(q) ||
          s.notes.toLowerCase().contains(q);
    }).toList();
  }

  int get activeCount => items.where((s) => s.status == 'Active').length;
  int get trialCount => items.where((s) => s.status == 'Trial').length;
  int get expiringSoonCount => items.where((s) => s.isExpiringSoon).length;
  int get inactiveOrExpiredCount =>
      items.where((s) => s.status == 'Expired' || s.status == 'Cancelled').length;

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
    if (isSaving.value) return false;
    try {
      isSaving.value = true;
      final created = await repository.runGuarded<SubscriptionItemModel>(
        (auth) => repository.api.createSubscription(auth, payload),
        (data) => SubscriptionItemModel.fromJson(
          Map<String, dynamic>.from((data['subscription'] as Map?) ?? {}),
        ),
        'Unable to save subscription.',
      );
      items.insert(0, created);
      SuperAdminDashboardController.refreshIfRegistered();
      Get.snackbar(
        'Subscription Created',
        '${created.planName} assigned to ${created.schoolName}.',
        backgroundColor: AppTheme.success,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Save Failed',
        e.toString().replaceFirst('Exception: ', ''),
        backgroundColor: AppTheme.danger,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> updateSubscription(
    String id,
    Map<String, dynamic> payload,
  ) async {
    if (isSaving.value) return false;
    try {
      isSaving.value = true;
      final json = await repository.putSubscription(id, payload);
      final updated = SubscriptionItemModel.fromJson(json);
      final idx = items.indexWhere((s) => s.id == id);
      if (idx != -1) items[idx] = updated;
      SuperAdminDashboardController.refreshIfRegistered();
      Get.snackbar(
        'Subscription Updated',
        '${updated.schoolName} subscription saved cleanly.',
        backgroundColor: AppTheme.success,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Update Failed',
        e.toString().replaceFirst('Exception: ', ''),
        backgroundColor: AppTheme.danger,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> renewSubscription(
    String id,
    Map<String, dynamic> payload,
  ) async {
    if (isSaving.value) return false;
    try {
      isSaving.value = true;
      final json = await repository.renewSubscription(id, payload);
      final updated = SubscriptionItemModel.fromJson(json);
      final idx = items.indexWhere((s) => s.id == id);
      if (idx != -1) items[idx] = updated;
      SuperAdminDashboardController.refreshIfRegistered();
      Get.snackbar(
        'Subscription Renewed',
        '${updated.schoolName} renewed until ${updated.expiryDate}.',
        backgroundColor: AppTheme.success,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Renewal Failed',
        e.toString().replaceFirst('Exception: ', ''),
        backgroundColor: AppTheme.danger,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isSaving.value = false;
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
      Get.snackbar(
        'Status Updated',
        'Subscription marked as $status.',
        backgroundColor: AppTheme.success,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Update Failed',
        e.toString().replaceFirst('Exception: ', ''),
        backgroundColor: AppTheme.danger,
        colorText: Colors.white,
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
      Get.snackbar(
        'Deleted',
        'Subscription record removed.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Delete Failed',
        e.toString().replaceFirst('Exception: ', ''),
        backgroundColor: AppTheme.danger,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}

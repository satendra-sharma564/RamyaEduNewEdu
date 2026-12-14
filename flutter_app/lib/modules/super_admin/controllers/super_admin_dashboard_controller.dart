import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/super_admin/services/super_admin_repository.dart';
import '../models/super_admin_stat_model.dart';

class SuperAdminActivityItem {
  final String title;
  final String category;
  final String? timestamp;

  const SuperAdminActivityItem({
    required this.title,
    required this.category,
    this.timestamp,
  });
}

class SuperAdminDashboardController extends GetxController {
  SuperAdminDashboardController({
    SuperAdminRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  SuperAdminRepository? _repository;
  final bool autoFetch;

  SuperAdminRepository get repository =>
      _repository ??= SuperAdminRepository();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  final RxInt totalSchools = 0.obs;
  final RxInt activeSchools = 0.obs;
  final RxInt activeSubscriptions = 0.obs;
  final RxInt activeLicenses = 0.obs;
  final RxDouble totalRevenue = 0.0.obs;
  final RxInt pendingPayments = 0.obs;
  final RxInt openTickets = 0.obs;
  final RxList<SuperAdminActivityItem> recentActivities =
      <SuperAdminActivityItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) {
      fetchDashboard();
    }
  }

  static void refreshIfRegistered() {
    if (Get.isRegistered<SuperAdminDashboardController>()) {
      final ctrl = Get.find<SuperAdminDashboardController>();
      if (ctrl.autoFetch) {
        ctrl.fetchDashboard();
      }
    }
  }

  Future<void> fetchDashboard() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final data = await repository.runGuarded<Map<String, dynamic>>(
        (auth) => repository.api.getDashboard(auth),
        (res) => Map<String, dynamic>.from((res['dashboard'] as Map?) ?? {}),
        'Unable to load Super Admin dashboard.',
      );

      totalSchools.value = (data['totalSchools'] as num?)?.toInt() ?? 0;
      activeSchools.value = (data['activeSchools'] as num?)?.toInt() ?? 0;
      activeSubscriptions.value =
          (data['activeSubscriptions'] as num?)?.toInt() ?? 0;
      activeLicenses.value = (data['activeLicenses'] as num?)?.toInt() ?? 0;
      totalRevenue.value = (data['totalRevenue'] as num?)?.toDouble() ?? 0.0;
      pendingPayments.value = (data['pendingPayments'] as num?)?.toInt() ?? 0;
      openTickets.value = (data['openTickets'] as num?)?.toInt() ?? 0;

      final rawActs = (data['recentActivities'] as List?) ?? const [];
      recentActivities.assignAll(
        rawActs.whereType<Map>().map(
              (m) => SuperAdminActivityItem(
                title: m['title']?.toString() ?? '',
                category: m['category']?.toString() ?? 'Update',
                timestamp: m['timestamp']?.toString(),
              ),
            ),
      );
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  List<SuperAdminStatModel> get stats => [
        SuperAdminStatModel(
          title: 'Total Schools',
          value: totalSchools.value.toString(),
          subtitle: '${activeSchools.value} active accounts',
          icon: Icons.apartment_outlined,
          color: const Color(0xFF2563EB),
        ),
        SuperAdminStatModel(
          title: 'Active Licenses',
          value: activeLicenses.value.toString(),
          subtitle: '${activeSubscriptions.value} active subscriptions',
          icon: Icons.verified_outlined,
          color: const Color(0xFF16A34A),
        ),
        SuperAdminStatModel(
          title: 'Total Revenue',
          value: '₹${totalRevenue.value.toStringAsFixed(0)}',
          subtitle: 'Confirmed paid transactions',
          icon: Icons.currency_rupee,
          color: const Color(0xFF7C3AED),
        ),
        SuperAdminStatModel(
          title: 'Pending / Tickets',
          value: '${pendingPayments.value} / ${openTickets.value}',
          subtitle: 'Pending payments & open tickets',
          icon: Icons.pending_actions_outlined,
          color: const Color(0xFFF59E0B),
        ),
      ];
}

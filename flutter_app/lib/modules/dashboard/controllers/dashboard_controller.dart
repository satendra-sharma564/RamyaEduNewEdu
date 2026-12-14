import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/dashboard/models/dashboard_stat_model.dart';
import 'package:ramyaedu_app/services/api/school_admin_repository.dart';

class RecentActivityItem {
  final String title;
  final String category;
  final String? timestamp;

  const RecentActivityItem({
    required this.title,
    required this.category,
    this.timestamp,
  });
}

class DashboardController extends GetxController {
  DashboardController({
    SchoolAdminRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  SchoolAdminRepository? _repository;
  final bool autoFetch;

  SchoolAdminRepository get repository =>
      _repository ??= SchoolAdminRepository();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  final RxInt totalStudents = 0.obs;
  final RxInt totalTeachers = 0.obs;
  final RxInt totalClasses = 0.obs;
  final RxDouble attendancePercent = 0.0.obs;
  final RxInt markedAttendanceToday = 0.obs;
  final RxInt presentToday = 0.obs;
  final RxDouble pendingFeesAmount = 0.0.obs;
  final RxList<RecentActivityItem> recentActivities =
      <RecentActivityItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) {
      fetchOverview();
    }
  }

  static void refreshIfRegistered() {
    if (Get.isRegistered<DashboardController>()) {
      final ctrl = Get.find<DashboardController>();
      if (ctrl.autoFetch) {
        ctrl.fetchOverview();
      }
    }
  }

  Future<void> fetchOverview() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final localDate = DateTime.now().toIso8601String().split('T').first;
      final ov = await repository.runGuarded<Map<String, dynamic>>(
        (auth) => repository.api.getDashboardOverview(auth, date: localDate),
        (data) => Map<String, dynamic>.from((data['overview'] as Map?) ?? {}),
        'Unable to load school overview.',
      );

      totalStudents.value = (ov['totalStudents'] as num?)?.toInt() ?? 0;
      totalTeachers.value = (ov['totalTeachers'] as num?)?.toInt() ?? 0;
      totalClasses.value = (ov['totalClasses'] as num?)?.toInt() ?? 0;
      attendancePercent.value =
          (ov['attendancePercent'] as num?)?.toDouble() ?? 0.0;
      markedAttendanceToday.value =
          (ov['markedAttendanceToday'] as num?)?.toInt() ?? 0;
      presentToday.value = (ov['presentToday'] as num?)?.toInt() ?? 0;
      pendingFeesAmount.value =
          (ov['pendingFeesAmount'] as num?)?.toDouble() ?? 0.0;

      final rawActs = (ov['recentActivities'] as List?) ?? const [];
      recentActivities.assignAll(
        rawActs.whereType<Map>().map(
              (m) => RecentActivityItem(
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

  List<DashboardStatModel> get stats => [
        DashboardStatModel(
          title: 'Total Students',
          value: totalStudents.value.toString(),
          subtitle: '${totalClasses.value} classes configured',
          icon: Icons.school_outlined,
          color: const Color(0xFF2563EB),
        ),
        DashboardStatModel(
          title: 'Teachers',
          value: totalTeachers.value.toString(),
          subtitle: 'Live school roster',
          icon: Icons.people_outline,
          color: const Color(0xFF7C3AED),
        ),
        DashboardStatModel(
          title: "Today's Attendance",
          value: markedAttendanceToday.value > 0
              ? '${attendancePercent.value.toStringAsFixed(1)}%'
              : 'Not marked',
          subtitle: markedAttendanceToday.value > 0
              ? '${presentToday.value}/${markedAttendanceToday.value} present today'
              : 'No attendance marked today',
          icon: Icons.fact_check_outlined,
          color: const Color(0xFF16A34A),
        ),
        DashboardStatModel(
          title: 'Pending Fees',
          value: '₹${pendingFeesAmount.value.toStringAsFixed(0)}',
          subtitle: 'Unpaid invoice balance',
          icon: Icons.payments_outlined,
          color: const Color(0xFFF59E0B),
        ),
      ];
}

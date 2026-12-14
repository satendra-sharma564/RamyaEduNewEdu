import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';
import '../../controllers/dashboard_controller.dart';

class AttendanceOverview extends StatelessWidget {
  const AttendanceOverview({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DashboardController>();

    return Obx(() {
      final marked = controller.markedAttendanceToday.value;
      final pct = controller.attendancePercent.value;
      final value = marked > 0 ? (pct / 100).clamp(0.0, 1.0) : 0.0;

      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Attendance Overview',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 20),
              const Text("Today's student attendance"),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: value,
                minHeight: 10,
                borderRadius: const BorderRadius.all(Radius.circular(10)),
                backgroundColor: const Color(0xFFE5EAF1),
                color: AppTheme.success,
              ),
              const SizedBox(height: 12),
              Text(
                marked > 0
                    ? '${pct.toStringAsFixed(1)}% Present (${controller.presentToday.value}/$marked students)'
                    : 'No attendance sheets submitted for today yet.',
              ),
            ],
          ),
        ),
      );
    });
  }
}

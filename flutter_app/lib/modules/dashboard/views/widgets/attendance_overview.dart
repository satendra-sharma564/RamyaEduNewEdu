import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/premium_ui_widgets.dart';
import '../../controllers/dashboard_controller.dart';

class AttendanceOverview extends StatelessWidget {
  const AttendanceOverview({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DashboardController>();

    return Obx(() {
      final marked = controller.markedAttendanceToday.value;
      final present = controller.presentToday.value;
      final pct = controller.attendancePercent.value;

      return PremiumSectionCard(
        title: 'Attendance Overview',
        subtitle: "Today's live campus participation",
        icon: Icons.pie_chart_rounded,
        accentColor: AppTheme.success,
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: (marked > 0 ? AppTheme.success : AppTheme.textSecondary)
                .withOpacity(0.10),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            marked > 0 ? '${pct.toStringAsFixed(1)}% Present' : 'Pending',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: marked > 0 ? AppTheme.success : AppTheme.textSecondary,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PremiumAttendanceGauge(
              percent: pct,
              present: present,
              total: marked,
              emptyLabel: 'No attendance sheets submitted for today yet.',
              accentColor: AppTheme.success,
            ),
            const SizedBox(height: 16),
            Text(
              marked > 0
                  ? '${pct.toStringAsFixed(1)}% Present ($present/$marked students)'
                  : "Today's student attendance will appear here once marked.",
              style: const TextStyle(
                fontSize: 12.5,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    });
  }
}

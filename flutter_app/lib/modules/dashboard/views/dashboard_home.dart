import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../controllers/dashboard_controller.dart';
import 'widgets/dashboard_stat_card.dart';
import 'widgets/attendance_overview.dart';
import 'widgets/recent_activities.dart';

class DashboardHome extends StatelessWidget {
  const DashboardHome({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = DashboardController();

    return Container(
      color: AppTheme.background,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 1000
              ? 4
              : constraints.maxWidth >= 600
                  ? 2
                  : 1;

          final wide = constraints.maxWidth >= 800;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Dashboard Overview',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text('Welcome back! Here is your school overview.'),
                const SizedBox(height: 24),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.stats.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    mainAxisExtent: 135,
                  ),
                  itemBuilder: (_, index) =>
                      DashboardStatCard(stat: controller.stats[index]),
                ),
                const SizedBox(height: 24),
                if (wide)
                  const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: AttendanceOverview()),
                      SizedBox(width: 16),
                      Expanded(child: RecentActivities()),
                    ],
                  )
                else
                  const Column(
                    children: [
                      AttendanceOverview(),
                      SizedBox(height: 16),
                      RecentActivities(),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

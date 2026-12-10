import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../models/dashboard_stat_model.dart';

class DashboardStatCard extends StatelessWidget {
  final DashboardStatModel stat;

  const DashboardStatCard({super.key, required this.stat});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: stat.color.withOpacity(0.10),
              child: Icon(stat.icon, color: stat.color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(stat.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 11,
                      )),
                  const SizedBox(height: 6),
                  Text(stat.value,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      )),
                  Text(stat.subtitle,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 9,
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

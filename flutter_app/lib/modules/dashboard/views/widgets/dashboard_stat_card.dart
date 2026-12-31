import 'package:flutter/material.dart';

import 'package:ramyaedu_app/shared/widgets/premium_ui_widgets.dart';
import '../../models/dashboard_stat_model.dart';

class DashboardStatCard extends StatelessWidget {
  final DashboardStatModel stat;
  final VoidCallback? onTap;

  const DashboardStatCard({
    super.key,
    required this.stat,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumStatCard(
      title: stat.title,
      value: stat.value,
      subtitle: stat.subtitle,
      icon: stat.icon,
      color: stat.color,
      onTap: onTap,
    );
  }
}

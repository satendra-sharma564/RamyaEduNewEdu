import 'package:flutter/material.dart';

import 'package:ramyaedu_app/shared/widgets/premium_ui_widgets.dart';
import '../../models/super_admin_stat_model.dart';

class SuperAdminStatCard extends StatelessWidget {
  final SuperAdminStatModel stat;
  final VoidCallback? onTap;

  const SuperAdminStatCard({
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

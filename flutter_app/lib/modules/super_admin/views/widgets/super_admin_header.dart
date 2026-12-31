import 'package:flutter/material.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/premium_ui_widgets.dart';

class SuperAdminHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onMenuPressed;
  final VoidCallback? onProfilePressed;

  const SuperAdminHeader({
    super.key,
    required this.title,
    this.onMenuPressed,
    this.onProfilePressed,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumHeaderBar(
      title: title,
      subtitle: 'Central Schools, Licensing & Platform Analytics',
      userLabel: 'Super Admin',
      userRoleLabel: 'Platform Owner',
      accentColor: AppTheme.violet,
      showMenuButton: onMenuPressed != null,
      onMenuTap: onMenuPressed,
      onProfilePressed: onProfilePressed,
    );
  }
}

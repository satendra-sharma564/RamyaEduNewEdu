import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/premium_ui_widgets.dart';
import '../controllers/school_admin_layout_controller.dart';

class SchoolAdminHeader extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onMenuTap;
  final VoidCallback? onProfilePressed;
  final bool showMenuButton;

  const SchoolAdminHeader({
    super.key,
    this.onMenuTap,
    this.onProfilePressed,
    this.showMenuButton = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(74);

  @override
  Widget build(BuildContext context) {
    final layoutCtrl = Get.isRegistered<SchoolAdminLayoutController>()
        ? Get.find<SchoolAdminLayoutController>()
        : null;

    if (layoutCtrl == null) {
      return PremiumHeaderBar(
        title: 'School Admin Panel',
        subtitle: 'Manage your school efficiently',
        userLabel: 'School Admin',
        userRoleLabel: 'Administrator',
        accentColor: AppTheme.indigo,
        showMenuButton: showMenuButton,
        onMenuTap: onMenuTap,
        onProfilePressed: onProfilePressed,
      );
    }

    return Obx(() {
      final idx = layoutCtrl.selectedIndex.value;
      final item = layoutCtrl.menuItems[idx];
      return PremiumHeaderBar(
        title: idx == 0 ? 'School Admin Panel' : item.title,
        subtitle:
            idx == 0 ? 'Manage your school efficiently' : item.subtitle,
        userLabel: 'School Admin',
        userRoleLabel: 'Administrator',
        accentColor: AppTheme.indigo,
        showMenuButton: showMenuButton,
        onMenuTap: onMenuTap,
        onProfilePressed: onProfilePressed,
      );
    });
  }
}

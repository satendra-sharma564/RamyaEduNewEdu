import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/premium_ui_widgets.dart';
import '../../controllers/super_admin_layout_controller.dart';

class SuperAdminSidebar extends StatelessWidget {
  const SuperAdminSidebar({super.key});

  static const List<IconData> _icons = [
    Icons.dashboard_rounded,
    Icons.apartment_rounded,
    Icons.subscriptions_rounded,
    Icons.verified_user_rounded,
    Icons.payments_rounded,
    Icons.analytics_rounded,
    Icons.support_agent_rounded,
    Icons.settings_rounded,
    Icons.person_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SuperAdminLayoutController>();
    final items = List.generate(
      controller.menuItems.length,
      (i) => SidebarNavItemData(
        title: controller.menuItems[i],
        icon: i < _icons.length ? _icons[i] : Icons.circle_outlined,
      ),
    );

    return Obx(() {
      return PremiumSidebarShell(
        portalBadge: 'PLATFORM ADMIN',
        footerText: 'RamyaEdu Central Console',
        accentColor: AppTheme.violet,
        width: 260,
        items: items,
        selectedIndex: controller.selectedIndex.value,
        onItemSelected: (index) {
          controller.selectMenu(index);
          if (Scaffold.maybeOf(context)?.isDrawerOpen == true) {
            Scaffold.maybeOf(context)?.closeDrawer();
          }
        },
      );
    });
  }
}

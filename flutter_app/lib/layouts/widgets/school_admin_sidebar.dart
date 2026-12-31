import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/premium_ui_widgets.dart';
import '../controllers/school_admin_layout_controller.dart';

class SchoolAdminSidebar extends StatelessWidget {
  final SchoolAdminLayoutController controller;
  final ValueChanged<int>? onItemSelected;

  const SchoolAdminSidebar({
    super.key,
    required this.controller,
    this.onItemSelected,
  });

  IconData _getIcon(String name) {
    switch (name) {
      case 'dashboard':
        return Icons.dashboard_rounded;
      case 'students':
        return Icons.school_rounded;
      case 'teachers':
        return Icons.people_rounded;
      case 'classes':
        return Icons.menu_book_rounded;
      case 'attendance':
        return Icons.fact_check_rounded;
      case 'fees':
        return Icons.payments_rounded;
      case 'exams':
        return Icons.assignment_rounded;
      case 'timetable':
        return Icons.calendar_month_rounded;
      case 'transport':
        return Icons.directions_bus_rounded;
      case 'library':
        return Icons.local_library_rounded;
      case 'notices':
        return Icons.campaign_rounded;
      case 'communication':
        return Icons.chat_bubble_rounded;
      case 'documents':
        return Icons.folder_rounded;
      case 'branding':
        return Icons.palette_rounded;
      case 'drive':
        return Icons.cloud_done_rounded;
      case 'settings':
        return Icons.settings_rounded;
      case 'profile':
        return Icons.account_circle_rounded;
      default:
        return Icons.circle_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final navItems = controller.menuItems
        .map(
          (item) => SidebarNavItemData(
            title: item.title,
            icon: _getIcon(item.iconName),
          ),
        )
        .toList();

    return Obx(() {
      return PremiumSidebarShell(
        portalBadge: 'SCHOOL ADMIN',
        footerText: 'RamyaEdu Support • Online',
        accentColor: AppTheme.indigo,
        items: navItems,
        selectedIndex: controller.selectedIndex.value,
        onItemSelected: (index) {
          controller.selectMenu(index);
          onItemSelected?.call(index);
        },
      );
    });
  }
}

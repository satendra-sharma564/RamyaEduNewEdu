import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_theme.dart';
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
        return Icons.dashboard_outlined;
      case 'students':
        return Icons.school_outlined;
      case 'teachers':
        return Icons.people_outline;
      case 'classes':
        return Icons.menu_book_outlined;
      case 'attendance':
        return Icons.fact_check_outlined;
      case 'fees':
        return Icons.payments_outlined;
      case 'exams':
        return Icons.assignment_outlined;
      case 'timetable':
        return Icons.calendar_month_outlined;
      case 'transport':
        return Icons.directions_bus_outlined;
      case 'library':
        return Icons.local_library_outlined;
      case 'notices':
        return Icons.campaign_outlined;
      case 'communication':
        return Icons.chat_bubble_outline;
      case 'documents':
        return Icons.folder_outlined;
      case 'branding':
        return Icons.palette_outlined;
      case 'drive':
        return Icons.cloud_outlined;
      case 'settings':
        return Icons.settings_outlined;
      case 'profile':
        return Icons.account_circle_outlined;
      default:
        return Icons.circle_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      color: AppTheme.primary,
      child: Column(
        children: [
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.school,
                    color: AppTheme.primary,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'RamyaEdu',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'SCHOOL ERP',
                        style: TextStyle(
                          color: Color(0xFFCBD5E1),
                          fontSize: 10,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'MAIN MENU',
                style: TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: controller.menuItems.length,
              itemBuilder: (context, index) {
                final item = controller.menuItems[index];

                // Each menu item independently observes selectedIndex.
                return Obx(() {
                  final isSelected = controller.selectedIndex.value == index;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        controller.selectMenu(index);
                        onItemSelected?.call(index);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color:
                              isSelected ? AppTheme.accent : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _getIcon(item.iconName),
                              color: Colors.white,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.chevron_right,
                                color: Colors.white,
                                size: 18,
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                });
              },
            ),
          ),
          const Divider(
            color: Color(0xFF40516B),
            height: 1,
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.support_agent,
                  color: Color(0xFFCBD5E1),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'RamyaEdu Support',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

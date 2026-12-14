import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';
import '../../controllers/super_admin_layout_controller.dart';

class SuperAdminSidebar extends StatelessWidget {
  const SuperAdminSidebar({super.key});

  static const List<IconData> _icons = [
    Icons.dashboard_outlined,
    Icons.apartment_outlined,
    Icons.subscriptions_outlined,
    Icons.verified_user_outlined,
    Icons.payments_outlined,
    Icons.analytics_outlined,
    Icons.support_agent_outlined,
    Icons.settings_outlined,
    Icons.person_outline,
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SuperAdminLayoutController>();

    return Container(
      width: 250,
      color: AppTheme.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(22, 28, 16, 28),
            child: Row(
              children: [
                Icon(Icons.school_rounded, color: Colors.white, size: 30),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'RamyaEdu',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 22),
            child: Text(
              'PLATFORM ADMINISTRATION',
              style: TextStyle(
                color: Color(0xFFB8C7DD),
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: controller.menuItems.length,
              itemBuilder: (context, index) {
                return Obx(() {
                  final isSelected = controller.selectedIndex.value == index;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        controller.selectMenu(index);
                        if (Scaffold.maybeOf(context)?.isDrawerOpen == true) {
                          Scaffold.maybeOf(context)?.closeDrawer();
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          color:
                              isSelected ? AppTheme.accent : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _icons[index],
                              color: Colors.white,
                              size: 19,
                            ),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Text(
                                controller.menuItems[index],
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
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
          const Divider(color: Color(0xFF40516C), height: 1),
          const Padding(
            padding: EdgeInsets.all(18),
            child: Text(
              'RamyaEdu ERP • Super Admin',
              style: TextStyle(
                color: Color(0xFFB8C7DD),
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

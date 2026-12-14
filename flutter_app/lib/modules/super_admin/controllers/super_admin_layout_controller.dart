import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/super_admin/controllers/super_admin_dashboard_controller.dart';

class SuperAdminLayoutController extends GetxController {
  final selectedIndex = 0.obs;

  final List<String> menuItems = [
    'Dashboard',
    'Schools',
    'Subscriptions',
    'Licenses',
    'Payments',
    'Reports & Analytics',
    'Support Tickets',
    'Platform Settings',
    'Admin Profile',
  ];

  void selectMenu(int index) {
    if (index >= 0 && index < menuItems.length) {
      selectedIndex.value = index;
      if (index == 0) {
        SuperAdminDashboardController.refreshIfRegistered();
      }
    }
  }

  String get selectedTitle {
    return menuItems[selectedIndex.value];
  }
}

import 'package:get/get.dart';

import 'parent_portal_controllers.dart';

class ParentMenuItem {
  final String title;
  final String subtitle;

  const ParentMenuItem({
    required this.title,
    required this.subtitle,
  });
}

class ParentLayoutController extends GetxController {
  final RxInt selectedIndex = 0.obs;

  final List<ParentMenuItem> menuItems = const [
    ParentMenuItem(title: 'Dashboard', subtitle: 'Child overview'),
    ParentMenuItem(title: 'Child Attendance', subtitle: 'Daily record'),
    ParentMenuItem(title: 'Fee Invoices', subtitle: 'Payments & dues'),
    ParentMenuItem(title: 'Exam Results', subtitle: 'Academic marks'),
    ParentMenuItem(title: 'Notices & Updates', subtitle: 'School messages'),
    ParentMenuItem(title: 'My Profile', subtitle: 'Account details'),
  ];

  void selectMenu(int index) {
    if (index >= 0 && index < menuItems.length) {
      selectedIndex.value = index;
      if (index == 0) {
        ParentPortalDashboardController.refreshIfRegistered();
      }
    }
  }

  String get selectedTitle => menuItems[selectedIndex.value].title;
}

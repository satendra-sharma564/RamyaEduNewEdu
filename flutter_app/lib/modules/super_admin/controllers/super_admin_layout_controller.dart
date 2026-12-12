import 'package:get/get.dart';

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
    selectedIndex.value = index;
  }

  String get selectedTitle {
    return menuItems[selectedIndex.value];
  }
}

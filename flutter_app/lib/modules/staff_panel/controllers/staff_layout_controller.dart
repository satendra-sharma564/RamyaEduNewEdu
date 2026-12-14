import 'package:get/get.dart';

class StaffLayoutController extends GetxController {
  final RxInt selectedIndex = 0.obs;

  final List<String> menuItems = const [
    'Dashboard',
    'Transport Desk',
    'Library Desk',
    'Fee Counter',
    'Notices & Directory',
    'My Profile',
  ];

  void selectMenu(int index) {
    if (index >= 0 && index < menuItems.length) {
      selectedIndex.value = index;
    }
  }
}

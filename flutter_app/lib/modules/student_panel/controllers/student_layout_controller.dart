import 'package:get/get.dart';

import 'student_portal_controllers.dart';

class StudentMenuItem {
  final String title;
  final String subtitle;

  const StudentMenuItem({
    required this.title,
    required this.subtitle,
  });
}

class StudentLayoutController extends GetxController {
  final RxInt selectedIndex = 0.obs;

  final List<StudentMenuItem> menuItems = const [
    StudentMenuItem(title: 'Dashboard', subtitle: 'Overview'),
    StudentMenuItem(title: 'My Attendance', subtitle: 'Daily record'),
    StudentMenuItem(title: 'Fee Invoices', subtitle: 'Dues & receipts'),
    StudentMenuItem(title: 'Exam Results', subtitle: 'Marks & grades'),
    StudentMenuItem(title: 'Class Timetable', subtitle: 'Weekly periods'),
    StudentMenuItem(title: 'Notice Board', subtitle: 'Circulars'),
    StudentMenuItem(title: 'My Profile', subtitle: 'Account details'),
  ];

  void selectMenu(int index) {
    if (index >= 0 && index < menuItems.length) {
      selectedIndex.value = index;
      if (index == 0) {
        StudentPortalDashboardController.refreshIfRegistered();
      }
    }
  }

  String get selectedTitle => menuItems[selectedIndex.value].title;
}

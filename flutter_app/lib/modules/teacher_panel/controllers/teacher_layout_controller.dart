import 'package:get/get.dart';

import 'teacher_dashboard_controller.dart';

class TeacherMenuItem {
  final String title;
  final String subtitle;

  const TeacherMenuItem({
    required this.title,
    required this.subtitle,
  });
}

class TeacherLayoutController extends GetxController {
  final RxInt selectedIndex = 0.obs;

  final List<TeacherMenuItem> menuItems = const [
    TeacherMenuItem(title: 'Dashboard', subtitle: 'Overview'),
    TeacherMenuItem(title: 'Classes & Students', subtitle: 'My rosters'),
    TeacherMenuItem(title: 'Mark Attendance', subtitle: 'Daily sheet'),
    TeacherMenuItem(title: 'Exams & Marks', subtitle: 'Grading'),
    TeacherMenuItem(title: 'Timetable', subtitle: 'Class schedule'),
    TeacherMenuItem(title: 'Notices', subtitle: 'Circulars'),
    TeacherMenuItem(title: 'My Profile', subtitle: 'Account details'),
  ];

  void selectMenu(int index) {
    if (index >= 0 && index < menuItems.length) {
      selectedIndex.value = index;
      if (index == 0) {
        TeacherDashboardController.refreshIfRegistered();
      }
    }
  }

  String get selectedTitle => menuItems[selectedIndex.value].title;
}

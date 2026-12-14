import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/dashboard/controllers/dashboard_controller.dart';

class SchoolAdminMenuItem {
  final String title;
  final String subtitle;
  final String iconName;

  const SchoolAdminMenuItem({
    required this.title,
    required this.subtitle,
    required this.iconName,
  });
}

class SchoolAdminLayoutController extends GetxController {
  final RxInt selectedIndex = 0.obs;

  final List<SchoolAdminMenuItem> menuItems = const [
    SchoolAdminMenuItem(
      title: 'Dashboard',
      subtitle: 'Overview',
      iconName: 'dashboard',
    ),
    SchoolAdminMenuItem(
      title: 'Students',
      subtitle: 'Student management',
      iconName: 'students',
    ),
    SchoolAdminMenuItem(
      title: 'Teachers & Staff',
      subtitle: 'Employee management',
      iconName: 'teachers',
    ),
    SchoolAdminMenuItem(
      title: 'Classes & Subjects',
      subtitle: 'Academic structure',
      iconName: 'classes',
    ),
    SchoolAdminMenuItem(
      title: 'Attendance',
      subtitle: 'Daily attendance',
      iconName: 'attendance',
    ),
    SchoolAdminMenuItem(
      title: 'Fees & Payments',
      subtitle: 'Fee management',
      iconName: 'fees',
    ),
    SchoolAdminMenuItem(
      title: 'Examinations & Results',
      subtitle: 'Exams and marks',
      iconName: 'exams',
    ),
    SchoolAdminMenuItem(
      title: 'Timetable',
      subtitle: 'Class schedules',
      iconName: 'timetable',
    ),
    SchoolAdminMenuItem(
      title: 'Transport',
      subtitle: 'Routes and vehicles',
      iconName: 'transport',
    ),
    SchoolAdminMenuItem(
      title: 'Library',
      subtitle: 'Books and circulation',
      iconName: 'library',
    ),
    SchoolAdminMenuItem(
      title: 'Notice Board',
      subtitle: 'School announcements',
      iconName: 'notices',
    ),
    SchoolAdminMenuItem(
      title: 'Communication',
      subtitle: 'Messages and updates',
      iconName: 'communication',
    ),
    SchoolAdminMenuItem(
      title: 'School Documents',
      subtitle: 'Document management',
      iconName: 'documents',
    ),
    SchoolAdminMenuItem(
      title: 'School Branding',
      subtitle: 'Logo and banner',
      iconName: 'branding',
    ),
    SchoolAdminMenuItem(
      title: 'Google Drive',
      subtitle: 'Drive integration',
      iconName: 'drive',
    ),
    SchoolAdminMenuItem(
      title: 'School Settings',
      subtitle: 'School configuration',
      iconName: 'settings',
    ),
    SchoolAdminMenuItem(
      title: 'Admin Profile',
      subtitle: 'Your account',
      iconName: 'profile',
    ),
  ];

  void selectMenu(int index) {
    if (index >= 0 && index < menuItems.length) {
      selectedIndex.value = index;
      if (index == 0) {
        DashboardController.refreshIfRegistered();
      }
    }
  }

  String get selectedTitle => menuItems[selectedIndex.value].title;
}

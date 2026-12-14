import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import '../controllers/student_layout_controller.dart';
import 'student_attendance_page.dart';
import 'student_dashboard_home.dart';
import 'student_fees_page.dart';
import 'student_notices_page.dart';
import 'student_profile_page.dart';
import 'student_results_page.dart';
import 'student_timetable_page.dart';

class StudentLayout extends StatefulWidget {
  const StudentLayout({super.key});

  @override
  State<StudentLayout> createState() => _StudentLayoutState();
}

class _StudentLayoutState extends State<StudentLayout> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const List<IconData> _icons = [
    Icons.dashboard_outlined,
    Icons.fact_check_outlined,
    Icons.payments_outlined,
    Icons.assignment_turned_in_outlined,
    Icons.schedule_outlined,
    Icons.campaign_outlined,
    Icons.person_outline,
  ];

  Widget _buildSidebar(
    StudentLayoutController controller, {
    bool closeDrawerOnTap = false,
  }) {
    return Container(
      width: 260,
      color: AppTheme.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(22, 28, 16, 22),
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
              'STUDENT PORTAL',
              style: TextStyle(
                color: Color(0xFFB8C7DD),
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: controller.menuItems.length,
              itemBuilder: (context, index) {
                return Obx(() {
                  final isSelected = controller.selectedIndex.value == index;
                  final item = controller.menuItems[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        controller.selectMenu(index);
                        if (closeDrawerOnTap) {
                          _scaffoldKey.currentState?.closeDrawer();
                        }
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
                            Icon(_icons[index], color: Colors.white, size: 19),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Text(
                                item.title,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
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
        ],
      ),
    );
  }

  PreferredSizeWidget _buildHeader(
    StudentLayoutController controller, {
    required bool showMenuButton,
  }) {
    return AppBar(
      toolbarHeight: 72,
      backgroundColor: AppTheme.surface,
      elevation: 0,
      automaticallyImplyLeading: false,
      leading: showMenuButton
          ? IconButton(
              tooltip: 'Open Menu',
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              icon: const Icon(Icons.menu),
            )
          : null,
      title: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              controller.selectedTitle,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'Student Portal',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
      actions: [
        InkWell(
          onTap: () => controller.selectMenu(6),
          borderRadius: BorderRadius.circular(50),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFE8EEFA),
              borderRadius: BorderRadius.circular(50),
            ),
            child: const Icon(Icons.person_outline, color: AppTheme.primary),
          ),
        ),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildContent(StudentLayoutController controller) {
    return Container(
      color: AppTheme.background,
      child: Obx(() {
        final index = controller.selectedIndex.value;
        return switch (index) {
          0 => const StudentDashboardHome(),
          1 => const StudentAttendancePage(),
          2 => const StudentFeesPage(),
          3 => const StudentResultsPage(),
          4 => const StudentTimetablePage(),
          5 => const StudentNoticesPage(),
          6 => const StudentProfilePage(),
          _ => const StudentDashboardHome(),
        };
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<StudentLayoutController>()
        ? Get.find<StudentLayoutController>()
        : Get.put(StudentLayoutController());

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1050;
        if (isDesktop) {
          return Scaffold(
            body: Row(
              children: [
                _buildSidebar(controller),
                Expanded(
                  child: Column(
                    children: [
                      _buildHeader(controller, showMenuButton: false),
                      Expanded(child: _buildContent(controller)),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          key: _scaffoldKey,
          appBar: _buildHeader(controller, showMenuButton: true),
          drawer: Drawer(
            width: 260,
            child: _buildSidebar(controller, closeDrawerOnTap: true),
          ),
          body: _buildContent(controller),
        );
      },
    );
  }
}

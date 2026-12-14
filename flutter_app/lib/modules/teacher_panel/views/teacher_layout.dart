import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import '../controllers/teacher_layout_controller.dart';
import 'teacher_attendance_page.dart';
import 'teacher_classes_page.dart';
import 'teacher_dashboard_home.dart';
import 'teacher_exams_page.dart';
import 'teacher_notices_page.dart';
import 'teacher_profile_page.dart';
import 'teacher_timetable_page.dart';

class TeacherLayout extends StatefulWidget {
  const TeacherLayout({super.key});

  @override
  State<TeacherLayout> createState() => _TeacherLayoutState();
}

class _TeacherLayoutState extends State<TeacherLayout> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const List<IconData> _icons = [
    Icons.dashboard_outlined,
    Icons.class_outlined,
    Icons.fact_check_outlined,
    Icons.assignment_outlined,
    Icons.schedule_outlined,
    Icons.campaign_outlined,
    Icons.person_outline,
  ];

  Widget _buildSidebar(
    TeacherLayoutController controller, {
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
              'TEACHER PORTAL',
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
    TeacherLayoutController controller, {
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
              'Teacher Portal',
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

  Widget _buildContent(TeacherLayoutController controller) {
    return Container(
      color: AppTheme.background,
      child: Obx(() {
        final index = controller.selectedIndex.value;
        return switch (index) {
          0 => const TeacherDashboardHome(),
          1 => const TeacherClassesPage(),
          2 => const TeacherAttendancePage(),
          3 => const TeacherExamsPage(),
          4 => const TeacherTimetablePage(),
          5 => const TeacherNoticesPage(),
          6 => const TeacherProfilePage(),
          _ => const TeacherDashboardHome(),
        };
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<TeacherLayoutController>()
        ? Get.find<TeacherLayoutController>()
        : Get.put(TeacherLayoutController());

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

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/premium_ui_widgets.dart';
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

  static const Color _teacherAccent = Color(0xFF0D9488);

  static const List<IconData> _icons = [
    Icons.dashboard_rounded,
    Icons.class_rounded,
    Icons.fact_check_rounded,
    Icons.assignment_rounded,
    Icons.schedule_rounded,
    Icons.campaign_rounded,
    Icons.person_rounded,
  ];

  Widget _buildSidebar(
    TeacherLayoutController controller, {
    bool closeDrawerOnTap = false,
  }) {
    final items = List.generate(
      controller.menuItems.length,
      (i) => SidebarNavItemData(
        title: controller.menuItems[i].title,
        icon: i < _icons.length ? _icons[i] : Icons.circle_outlined,
      ),
    );

    return Obx(() {
      return PremiumSidebarShell(
        portalBadge: 'TEACHER PORTAL',
        footerText: 'Classroom Sync Active',
        accentColor: _teacherAccent,
        items: items,
        selectedIndex: controller.selectedIndex.value,
        onItemSelected: (index) {
          controller.selectMenu(index);
          if (closeDrawerOnTap) {
            _scaffoldKey.currentState?.closeDrawer();
          }
        },
      );
    });
  }

  PreferredSizeWidget _buildHeader(
    TeacherLayoutController controller, {
    required bool showMenuButton,
  }) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(74),
      child: Obx(() {
        return PremiumHeaderBar(
          title: controller.selectedTitle,
          subtitle: 'Teacher Portal • Classes, Attendance & Exams',
          userLabel: 'Faculty',
          userRoleLabel: 'Teacher Account',
          accentColor: _teacherAccent,
          showMenuButton: showMenuButton,
          onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
          onProfilePressed: () => controller.selectMenu(6),
        );
      }),
    );
  }

  Widget _buildContent(TeacherLayoutController controller) {
    return Container(
      color: AppTheme.background,
      child: Column(
        children: [
          const SubscriptionReadOnlyBanner(),
          Expanded(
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
          ),
        ],
      ),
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
            width: 264,
            child: _buildSidebar(controller, closeDrawerOnTap: true),
          ),
          body: _buildContent(controller),
        );
      },
    );
  }
}

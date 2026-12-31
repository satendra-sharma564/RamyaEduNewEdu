import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/premium_ui_widgets.dart';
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

  static const Color _studentAccent = AppTheme.sky;

  static const List<IconData> _icons = [
    Icons.dashboard_rounded,
    Icons.fact_check_rounded,
    Icons.payments_rounded,
    Icons.assignment_turned_in_rounded,
    Icons.schedule_rounded,
    Icons.campaign_rounded,
    Icons.person_rounded,
  ];

  Widget _buildSidebar(
    StudentLayoutController controller, {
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
        portalBadge: 'STUDENT PORTAL',
        footerText: 'Student Academic Hub',
        accentColor: _studentAccent,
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
    StudentLayoutController controller, {
    required bool showMenuButton,
  }) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(74),
      child: Obx(() {
        return PremiumHeaderBar(
          title: controller.selectedTitle,
          subtitle: 'Student Portal • Attendance, Fees & Results',
          userLabel: 'Student',
          userRoleLabel: 'Learner Account',
          accentColor: _studentAccent,
          showMenuButton: showMenuButton,
          onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
          onProfilePressed: () => controller.selectMenu(6),
        );
      }),
    );
  }

  Widget _buildContent(StudentLayoutController controller) {
    return Container(
      color: AppTheme.background,
      child: Column(
        children: [
          const SubscriptionReadOnlyBanner(),
          Expanded(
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
          ),
        ],
      ),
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
            width: 264,
            child: _buildSidebar(controller, closeDrawerOnTap: true),
          ),
          body: _buildContent(controller),
        );
      },
    );
  }
}

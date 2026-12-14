import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import '../controllers/parent_layout_controller.dart';
import '../controllers/parent_portal_controllers.dart';
import 'parent_attendance_page.dart';
import 'parent_dashboard_home.dart';
import 'parent_fees_page.dart';
import 'parent_notices_page.dart';
import 'parent_profile_page.dart';
import 'parent_results_page.dart';

class ParentLayout extends StatefulWidget {
  const ParentLayout({super.key});

  @override
  State<ParentLayout> createState() => _ParentLayoutState();
}

class _ParentLayoutState extends State<ParentLayout> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const List<IconData> _icons = [
    Icons.dashboard_outlined,
    Icons.fact_check_outlined,
    Icons.payments_outlined,
    Icons.assignment_turned_in_outlined,
    Icons.campaign_outlined,
    Icons.person_outline,
  ];

  Widget _buildSidebar(
    ParentLayoutController controller, {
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
              'PARENT PORTAL',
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
    ParentLayoutController controller,
    ParentPortalDashboardController dashCtrl, {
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
              'Parent Portal',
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
        Obx(() {
          final children = dashCtrl.dashboard.value.children;
          if (children.length <= 1) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: DropdownButton<String>(
              value: dashCtrl.selectedChildId.value.isNotEmpty
                  ? dashCtrl.selectedChildId.value
                  : children.first.studentId,
              underline: const SizedBox.shrink(),
              items: children
                  .map(
                    (c) => DropdownMenuItem(
                      value: c.studentId,
                      child: Text('${c.name} (${c.className}-${c.section})'),
                    ),
                  )
                  .toList(),
              onChanged: (sid) {
                if (sid != null) dashCtrl.selectChild(sid);
              },
            ),
          );
        }),
        InkWell(
          onTap: () => controller.selectMenu(5),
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

  Widget _buildContent(ParentLayoutController controller) {
    return Container(
      color: AppTheme.background,
      child: Obx(() {
        final index = controller.selectedIndex.value;
        return switch (index) {
          0 => const ParentDashboardHome(),
          1 => const ParentAttendancePage(),
          2 => const ParentFeesPage(),
          3 => const ParentResultsPage(),
          4 => const ParentNoticesPage(),
          5 => const ParentProfilePage(),
          _ => const ParentDashboardHome(),
        };
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ParentLayoutController>()
        ? Get.find<ParentLayoutController>()
        : Get.put(ParentLayoutController());
    final dashCtrl = Get.isRegistered<ParentPortalDashboardController>()
        ? Get.find<ParentPortalDashboardController>()
        : Get.put(ParentPortalDashboardController());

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
                      _buildHeader(controller, dashCtrl, showMenuButton: false),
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
          appBar: _buildHeader(controller, dashCtrl, showMenuButton: true),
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

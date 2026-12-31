import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/premium_ui_widgets.dart';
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

  static const Color _parentAccent = AppTheme.warning;

  static const List<IconData> _icons = [
    Icons.dashboard_rounded,
    Icons.fact_check_rounded,
    Icons.payments_rounded,
    Icons.assignment_turned_in_rounded,
    Icons.campaign_rounded,
    Icons.person_rounded,
  ];

  Widget _buildSidebar(
    ParentLayoutController controller, {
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
        portalBadge: 'PARENT PORTAL',
        footerText: 'Family Connect Active',
        accentColor: _parentAccent,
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
    ParentLayoutController controller,
    ParentPortalDashboardController dashCtrl, {
    required bool showMenuButton,
  }) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(74),
      child: Obx(() {
        final children = dashCtrl.dashboard.value.children;
        final childSwitcher = children.length <= 1
            ? null
            : Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceMuted,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: AppTheme.border),
                ),
                child: DropdownButton<String>(
                  value: dashCtrl.selectedChildId.value.isNotEmpty
                      ? dashCtrl.selectedChildId.value
                      : children.first.studentId,
                  underline: const SizedBox.shrink(),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                  items: children
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.studentId,
                          child:
                              Text('${c.name} (${c.className}-${c.section})'),
                        ),
                      )
                      .toList(),
                  onChanged: (sid) {
                    if (sid != null) dashCtrl.selectChild(sid);
                  },
                ),
              );

        return PremiumHeaderBar(
          title: controller.selectedTitle,
          subtitle: 'Parent Portal • Child Progress & Fees',
          userLabel: dashCtrl.dashboard.value.parentName.isNotEmpty
              ? dashCtrl.dashboard.value.parentName
              : 'Parent',
          userRoleLabel: 'Guardian Account',
          accentColor: _parentAccent,
          showMenuButton: showMenuButton,
          onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
          onProfilePressed: () => controller.selectMenu(5),
          trailingChip: childSwitcher,
        );
      }),
    );
  }

  Widget _buildContent(ParentLayoutController controller) {
    return Container(
      color: AppTheme.background,
      child: Column(
        children: [
          const SubscriptionReadOnlyBanner(),
          Expanded(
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
          ),
        ],
      ),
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
            width: 264,
            child: _buildSidebar(controller, closeDrawerOnTap: true),
          ),
          body: _buildContent(controller),
        );
      },
    );
  }
}

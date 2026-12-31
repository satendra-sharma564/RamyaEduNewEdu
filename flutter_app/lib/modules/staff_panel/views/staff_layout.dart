import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/premium_ui_widgets.dart';
import '../controllers/staff_layout_controller.dart';
import '../controllers/staff_portal_controllers.dart';
import 'staff_dashboard_home.dart';
import 'staff_fees_page.dart';
import 'staff_library_page.dart';
import 'staff_notices_page.dart';
import 'staff_profile_page.dart';
import 'staff_transport_page.dart';

class StaffLayout extends StatefulWidget {
  const StaffLayout({super.key});

  @override
  State<StaffLayout> createState() => _StaffLayoutState();
}

class _StaffLayoutState extends State<StaffLayout> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const Color _staffAccent = Color(0xFF7C3AED);

  static const List<IconData> _icons = [
    Icons.dashboard_rounded,
    Icons.directions_bus_rounded,
    Icons.local_library_rounded,
    Icons.payments_rounded,
    Icons.campaign_rounded,
    Icons.person_rounded,
  ];

  Widget _buildSidebar(
    StaffLayoutController controller, {
    bool closeDrawerOnTap = false,
  }) {
    final items = List.generate(
      controller.menuItems.length,
      (i) => SidebarNavItemData(
        title: controller.menuItems[i],
        icon: i < _icons.length ? _icons[i] : Icons.circle_outlined,
      ),
    );

    return Obx(() {
      return PremiumSidebarShell(
        portalBadge: 'STAFF PORTAL',
        footerText: 'Operations Desk Online',
        accentColor: _staffAccent,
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

  Widget _buildHeader(
    StaffLayoutController layoutCtrl,
    StaffPortalDashboardController dashCtrl,
    bool isDesktop,
  ) {
    return Obx(() {
      final title = layoutCtrl.menuItems[layoutCtrl.selectedIndex.value];
      final schoolName = dashCtrl.dashboard.value.schoolName;
      final profile = dashCtrl.dashboard.value.profile;
      final name = profile.name.isNotEmpty ? profile.name : 'Staff Member';
      final dept = profile.subjectOrDepartment.isNotEmpty
          ? profile.subjectOrDepartment
          : (profile.roleCategory.isNotEmpty
              ? profile.roleCategory
              : 'Campus Operations');

      return PremiumHeaderBar(
        title: title,
        subtitle: schoolName.isNotEmpty
            ? schoolName
            : 'Transport, Library & Fee Counter',
        userLabel: name,
        userRoleLabel: dept,
        accentColor: _staffAccent,
        showMenuButton: !isDesktop,
        onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
        onProfilePressed: () => layoutCtrl.selectMenu(5),
      );
    });
  }

  Widget _buildPage(int index) {
    switch (index) {
      case 0:
        return const StaffDashboardHome();
      case 1:
        return const StaffTransportPage();
      case 2:
        return const StaffLibraryPage();
      case 3:
        return const StaffFeesPage();
      case 4:
        return const StaffNoticesPage();
      case 5:
        return const StaffProfilePage();
      default:
        return const StaffDashboardHome();
    }
  }

  @override
  Widget build(BuildContext context) {
    final layoutCtrl = Get.isRegistered<StaffLayoutController>()
        ? Get.find<StaffLayoutController>()
        : Get.put(StaffLayoutController());
    final dashCtrl = Get.isRegistered<StaffPortalDashboardController>()
        ? Get.find<StaffPortalDashboardController>()
        : Get.put(StaffPortalDashboardController());

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 960;
        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: AppTheme.background,
          drawer: isDesktop
              ? null
              : Drawer(
                  width: 264,
                  child: _buildSidebar(layoutCtrl, closeDrawerOnTap: true),
                ),
          body: Row(
            children: [
              if (isDesktop) _buildSidebar(layoutCtrl),
              Expanded(
                child: Column(
                  children: [
                    _buildHeader(layoutCtrl, dashCtrl, isDesktop),
                    const SubscriptionReadOnlyBanner(),
                    Expanded(
                      child: Obx(
                        () => _buildPage(layoutCtrl.selectedIndex.value),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

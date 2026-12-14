import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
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

  static const List<IconData> _icons = [
    Icons.dashboard_outlined,
    Icons.directions_bus_outlined,
    Icons.local_library_outlined,
    Icons.payments_outlined,
    Icons.campaign_outlined,
    Icons.person_outline,
  ];

  Widget _buildSidebar(
    StaffLayoutController controller, {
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
              'STAFF PORTAL',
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
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white.withOpacity(0.15)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _icons[index],
                              color: Colors.white,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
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

  Widget _buildHeader(
    BuildContext context,
    StaffLayoutController layoutCtrl,
    StaffPortalDashboardController dashCtrl,
    bool isDesktop,
  ) {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(
        children: [
          if (!isDesktop) ...[
            IconButton(
              icon: const Icon(Icons.menu, color: AppTheme.textPrimary),
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Obx(() {
              final title =
                  layoutCtrl.menuItems[layoutCtrl.selectedIndex.value];
              final schoolName = dashCtrl.dashboard.value.schoolName;
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  if (schoolName.isNotEmpty)
                    Text(
                      schoolName,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                ],
              );
            }),
          ),
          Obx(() {
            final profile = dashCtrl.dashboard.value.profile;
            final name =
                profile.name.isNotEmpty ? profile.name : 'Staff Member';
            final dept = profile.subjectOrDepartment.isNotEmpty
                ? profile.subjectOrDepartment
                : profile.roleCategory;
            return InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => layoutCtrl.selectMenu(5),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.background,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: AppTheme.primary,
                      child: Text(
                        name[0].toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          dept,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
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
                  child: _buildSidebar(layoutCtrl, closeDrawerOnTap: true),
                ),
          body: Row(
            children: [
              if (isDesktop) _buildSidebar(layoutCtrl),
              Expanded(
                child: Column(
                  children: [
                    _buildHeader(context, layoutCtrl, dashCtrl, isDesktop),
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

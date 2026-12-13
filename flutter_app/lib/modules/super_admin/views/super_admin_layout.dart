import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_theme.dart';
import '../controllers/super_admin_layout_controller.dart';
import 'schools/schools_page.dart';
import 'super_admin_dashboard_home.dart';
import 'super_admin_menu_pages.dart';
import 'super_admin_profile_page.dart';
import 'widgets/super_admin_header.dart';
import 'widgets/super_admin_sidebar.dart';

class SuperAdminLayout extends StatelessWidget {
  const SuperAdminLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SuperAdminLayoutController>();

    return Scaffold(
      backgroundColor: AppTheme.background,
      drawer: MediaQuery.sizeOf(context).width < 900
          ? const Drawer(
              width: 270,
              child: SuperAdminSidebar(),
            )
          : null,
      body: SafeArea(
        child: Row(
          children: [
            if (MediaQuery.sizeOf(context).width >= 900)
              const SuperAdminSidebar(),
            Expanded(
              child: Column(
                children: [
                  Builder(
                    builder: (scaffoldContext) {
                      return Obx(
                        () => SuperAdminHeader(
                          title: controller.selectedTitle,
                          onMenuPressed: MediaQuery.sizeOf(context).width < 900
                              ? () => Scaffold.of(
                                    scaffoldContext,
                                  ).openDrawer()
                              : null,
                          onProfilePressed: () {
                            controller.selectMenu(8);
                          },
                        ),
                      );
                    },
                  ),
                  Expanded(
                    child: Obx(() {
                      final selectedIndex = controller.selectedIndex.value;

                      if (selectedIndex == 0) {
                        return const SuperAdminDashboardHome();
                      }

                      if (selectedIndex == 1) {
                        return const SchoolsPage();
                      }

                      if (selectedIndex == 8) {
                        return const SuperAdminProfilePage();
                      }

                      return SuperAdminMenuPage.fromIndex(
                        selectedIndex,
                      );
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

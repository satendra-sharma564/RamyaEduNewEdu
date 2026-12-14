import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_theme.dart';
import '../controllers/super_admin_layout_controller.dart';
import 'licenses_page.dart';
import 'payments_page.dart';
import 'platform_settings_page.dart';
import 'reports_analytics_page.dart';
import 'schools/schools_page.dart';
import 'subscriptions_page.dart';
import 'super_admin_dashboard_home.dart';
import 'super_admin_profile_page.dart';
import 'support_tickets_page.dart';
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
                      return switch (selectedIndex) {
                        0 => const SuperAdminDashboardHome(),
                        1 => const SchoolsPage(),
                        2 => const SubscriptionsPage(),
                        3 => const LicensesPage(),
                        4 => const PaymentsPage(),
                        5 => const ReportsAnalyticsPage(),
                        6 => const SupportTicketsPage(),
                        7 => const PlatformSettingsPage(),
                        8 => const SuperAdminProfilePage(),
                        _ => const SuperAdminDashboardHome(),
                      };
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

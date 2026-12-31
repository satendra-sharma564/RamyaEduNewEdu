import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/premium_ui_widgets.dart';
import '../../modules/attendance/views/attendance_page.dart';
import '../../modules/classes/views/classes_page.dart';
import '../../modules/communication/views/communication_page.dart';
import '../../modules/dashboard/views/dashboard_home.dart';
import '../../modules/examinations/views/examinations_page.dart';
import '../../modules/fees/views/fees_page.dart';
import '../../modules/library/views/library_page.dart';
import '../../modules/notices/views/notices_page.dart';
import '../../modules/school_admin/controllers/google_drive_controller.dart';
import '../../modules/school_admin/views/google_drive_page.dart';
import '../../modules/school_admin/views/school_branding_page.dart';
import '../../modules/school_admin/views/school_documents_page.dart';
import '../../modules/settings/views/school_settings_page.dart';
import '../../modules/students/views/student_home.dart';
import '../../modules/teachers/views/teachers_page.dart';
import '../../modules/timetable/views/timetable_page.dart';
import '../../modules/transport/views/transport_page.dart';
import '../controllers/school_admin_layout_controller.dart';
import '../widgets/school_admin_header.dart';
import '../widgets/school_admin_sidebar.dart';
import 'school_admin_profile_page.dart';

class SchoolAdminLayout extends StatefulWidget {
  const SchoolAdminLayout({super.key});

  @override
  State<SchoolAdminLayout> createState() => _SchoolAdminLayoutState();
}

class _SchoolAdminLayoutState extends State<SchoolAdminLayout> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  static bool _handledDriveCallback = false;

  @override
  void initState() {
    super.initState();
    _handleDriveOAuthReturnIfAny();
  }

  void _handleDriveOAuthReturnIfAny() {
    if (_handledDriveCallback) return;
    final driveParam = Uri.base.queryParameters['googleDrive'];
    if (driveParam == null || driveParam.isEmpty) return;
    _handledDriveCallback = true;

    final message = Uri.base.queryParameters['message'];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final layoutCtrl = Get.isRegistered<SchoolAdminLayoutController>()
          ? Get.find<SchoolAdminLayoutController>()
          : Get.put(SchoolAdminLayoutController());
      layoutCtrl.selectMenu(14);
      if (Get.isRegistered<GoogleDriveController>()) {
        Get.find<GoogleDriveController>().refreshAll();
      }
      if (driveParam == 'connected') {
        Get.snackbar(
          'Google Drive Connected',
          'Your school Google Drive account is now linked.',
          backgroundColor: Colors.green.shade600,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Google Drive Connection Failed',
          (message != null && message.isNotEmpty)
              ? message
              : 'Unable to complete Google Drive authorization.',
          backgroundColor: Colors.red.shade600,
          colorText: Colors.white,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<SchoolAdminLayoutController>()
        ? Get.find<SchoolAdminLayoutController>()
        : Get.put(SchoolAdminLayoutController());

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1100;

        if (isDesktop) {
          return Scaffold(
            body: Row(
              children: [
                SchoolAdminSidebar(
                  controller: controller,
                ),
                Expanded(
                  child: Column(
                    children: [
                      SchoolAdminHeader(
                        showMenuButton: false,
                        onProfilePressed: () {
                          controller.selectMenu(16);
                        },
                      ),
                      Expanded(
                        child: _buildContent(controller),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          key: _scaffoldKey,
          appBar: SchoolAdminHeader(
            onMenuTap: () {
              _scaffoldKey.currentState?.openDrawer();
            },
            onProfilePressed: () {
              controller.selectMenu(16);
            },
          ),
          drawer: Drawer(
            width: 280,
            child: SchoolAdminSidebar(
              controller: controller,
              onItemSelected: (_) {
                _scaffoldKey.currentState?.closeDrawer();
              },
            ),
          ),
          body: _buildContent(controller),
        );
      },
    );
  }

  Widget _buildContent(SchoolAdminLayoutController controller) {
    return Container(
      color: AppTheme.background,
      child: Column(
        children: [
          const SubscriptionReadOnlyBanner(),
          Expanded(
            child: Obx(() {
              final index = controller.selectedIndex.value;

              return switch (index) {
                0 => const DashboardHome(),
                1 => const StudentHome(),
                2 => const TeachersPage(),
                3 => const ClassesPage(),
                4 => const AttendancePage(),
                5 => const FeesPage(),
                6 => const ExaminationsPage(),
                7 => const TimetablePage(),
                8 => const TransportPage(),
                9 => const LibraryPage(),
                10 => const NoticesPage(),
                11 => const CommunicationPage(),
                12 => const SchoolDocumentsPage(),
                13 => const SchoolBrandingPage(),
                14 => const GoogleDrivePage(),
                15 => const SchoolSettingsPage(),
                16 => const SchoolAdminProfilePage(),
                _ => const DashboardHome(),
              };
            }),
          ),
        ],
      ),
    );
  }
}

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/layouts/views/school_admin_layout.dart';
import 'package:ramyaedu_app/modules/attendance/controllers/attendance_controller.dart';
import 'package:ramyaedu_app/modules/attendance/models/attendance_sheet_model.dart';
import 'package:ramyaedu_app/modules/attendance/views/attendance_page.dart';
import 'package:ramyaedu_app/modules/auth/models/auth_me_response.dart';
import 'package:ramyaedu_app/modules/classes/controllers/classes_controller.dart';
import 'package:ramyaedu_app/modules/classes/models/school_class_model.dart';
import 'package:ramyaedu_app/modules/classes/views/classes_page.dart';
import 'package:ramyaedu_app/modules/communication/controllers/communication_controller.dart';
import 'package:ramyaedu_app/modules/communication/models/communication_message_model.dart';
import 'package:ramyaedu_app/modules/communication/views/communication_page.dart';
import 'package:ramyaedu_app/modules/dashboard/controllers/dashboard_controller.dart';
import 'package:ramyaedu_app/modules/dashboard/views/dashboard_home.dart';
import 'package:ramyaedu_app/modules/examinations/controllers/examinations_controller.dart';
import 'package:ramyaedu_app/modules/examinations/views/examinations_page.dart';
import 'package:ramyaedu_app/modules/fees/controllers/fees_controller.dart';
import 'package:ramyaedu_app/modules/fees/views/fees_page.dart';
import 'package:ramyaedu_app/modules/library/controllers/library_controller.dart';
import 'package:ramyaedu_app/modules/library/models/library_book_model.dart';
import 'package:ramyaedu_app/modules/library/views/library_page.dart';
import 'package:ramyaedu_app/modules/notices/controllers/notices_controller.dart';
import 'package:ramyaedu_app/modules/notices/models/notice_item_model.dart';
import 'package:ramyaedu_app/modules/notices/views/notices_page.dart';
import 'package:ramyaedu_app/modules/parent_panel/controllers/parent_layout_controller.dart';
import 'package:ramyaedu_app/modules/parent_panel/controllers/parent_portal_controllers.dart';
import 'package:ramyaedu_app/modules/parent_panel/models/parent_portal_models.dart';
import 'package:ramyaedu_app/modules/parent_panel/views/parent_attendance_page.dart';
import 'package:ramyaedu_app/modules/parent_panel/views/parent_dashboard_home.dart';
import 'package:ramyaedu_app/modules/parent_panel/views/parent_fees_page.dart';
import 'package:ramyaedu_app/modules/parent_panel/views/parent_layout.dart';
import 'package:ramyaedu_app/modules/parent_panel/views/parent_notices_page.dart';
import 'package:ramyaedu_app/modules/parent_panel/views/parent_profile_page.dart';
import 'package:ramyaedu_app/modules/parent_panel/views/parent_results_page.dart';
import 'package:ramyaedu_app/modules/school_admin/controllers/google_drive_controller.dart';
import 'package:ramyaedu_app/modules/school_admin/models/google_drive_models.dart';
import 'package:ramyaedu_app/modules/school_admin/models/school_branding_model.dart';
import 'package:ramyaedu_app/modules/school_admin/services/google_drive_repository.dart';
import 'package:ramyaedu_app/modules/school_admin/views/google_drive_page.dart';
import 'package:ramyaedu_app/modules/school_admin/views/school_documents_page.dart';
import 'package:ramyaedu_app/modules/settings/controllers/school_settings_controller.dart';
import 'package:ramyaedu_app/modules/settings/views/school_settings_page.dart';
import 'package:ramyaedu_app/modules/staff_panel/controllers/staff_layout_controller.dart';
import 'package:ramyaedu_app/modules/staff_panel/controllers/staff_portal_controllers.dart';
import 'package:ramyaedu_app/modules/staff_panel/models/staff_portal_models.dart';
import 'package:ramyaedu_app/modules/staff_panel/views/staff_fees_page.dart';
import 'package:ramyaedu_app/modules/staff_panel/views/staff_layout.dart';
import 'package:ramyaedu_app/modules/staff_panel/views/staff_library_page.dart';
import 'package:ramyaedu_app/modules/staff_panel/views/staff_notices_page.dart';
import 'package:ramyaedu_app/modules/staff_panel/views/staff_profile_page.dart';
import 'package:ramyaedu_app/modules/staff_panel/views/staff_transport_page.dart';
import 'package:ramyaedu_app/modules/students/controllers/add_student_controller.dart';
import 'package:ramyaedu_app/modules/students/controllers/student_controller.dart';
import 'package:ramyaedu_app/modules/students/models/student_model.dart';
import 'package:ramyaedu_app/modules/students/views/student_admission_form.dart';
import 'package:ramyaedu_app/modules/students/views/student_home.dart';
import 'package:ramyaedu_app/modules/student_panel/controllers/student_layout_controller.dart';
import 'package:ramyaedu_app/modules/student_panel/controllers/student_portal_controllers.dart';
import 'package:ramyaedu_app/modules/student_panel/models/student_portal_models.dart';
import 'package:ramyaedu_app/modules/student_panel/views/student_attendance_page.dart';
import 'package:ramyaedu_app/modules/student_panel/views/student_dashboard_home.dart';
import 'package:ramyaedu_app/modules/student_panel/views/student_fees_page.dart';
import 'package:ramyaedu_app/modules/student_panel/views/student_layout.dart';
import 'package:ramyaedu_app/modules/student_panel/views/student_notices_page.dart';
import 'package:ramyaedu_app/modules/student_panel/views/student_profile_page.dart';
import 'package:ramyaedu_app/modules/student_panel/views/student_results_page.dart';
import 'package:ramyaedu_app/modules/student_panel/views/student_timetable_page.dart';
import 'package:ramyaedu_app/modules/super_admin/controllers/analytics_controller.dart';
import 'package:ramyaedu_app/modules/super_admin/controllers/licenses_controller.dart';
import 'package:ramyaedu_app/modules/super_admin/controllers/payments_controller.dart';
import 'package:ramyaedu_app/modules/super_admin/controllers/platform_settings_controller.dart';
import 'package:ramyaedu_app/modules/super_admin/controllers/subscriptions_controller.dart';
import 'package:ramyaedu_app/modules/super_admin/controllers/super_admin_dashboard_controller.dart';
import 'package:ramyaedu_app/modules/super_admin/controllers/super_admin_layout_controller.dart';
import 'package:ramyaedu_app/modules/super_admin/controllers/support_tickets_controller.dart';
import 'package:ramyaedu_app/modules/super_admin/models/license_item_model.dart';
import 'package:ramyaedu_app/modules/super_admin/models/payment_record_model.dart';
import 'package:ramyaedu_app/modules/super_admin/models/platform_settings_model.dart';
import 'package:ramyaedu_app/modules/super_admin/models/subscription_item_model.dart';
import 'package:ramyaedu_app/modules/super_admin/models/support_ticket_model.dart';
import 'package:ramyaedu_app/modules/super_admin/views/licenses_page.dart';
import 'package:ramyaedu_app/modules/super_admin/views/payments_page.dart';
import 'package:ramyaedu_app/modules/super_admin/views/platform_settings_page.dart';
import 'package:ramyaedu_app/modules/super_admin/views/reports_analytics_page.dart';
import 'package:ramyaedu_app/modules/super_admin/views/subscriptions_page.dart';
import 'package:ramyaedu_app/modules/super_admin/views/super_admin_dashboard_home.dart';
import 'package:ramyaedu_app/modules/super_admin/views/super_admin_layout.dart';
import 'package:ramyaedu_app/modules/super_admin/views/support_tickets_page.dart';
import 'package:ramyaedu_app/modules/teachers/controllers/teachers_controller.dart';
import 'package:ramyaedu_app/modules/teachers/models/staff_member_model.dart';
import 'package:ramyaedu_app/modules/teachers/views/teachers_page.dart';
import 'package:ramyaedu_app/modules/teacher_panel/controllers/teacher_attendance_controller.dart';
import 'package:ramyaedu_app/modules/teacher_panel/controllers/teacher_classes_controller.dart';
import 'package:ramyaedu_app/modules/teacher_panel/controllers/teacher_dashboard_controller.dart';
import 'package:ramyaedu_app/modules/teacher_panel/controllers/teacher_exams_controller.dart';
import 'package:ramyaedu_app/modules/teacher_panel/controllers/teacher_layout_controller.dart';
import 'package:ramyaedu_app/modules/teacher_panel/controllers/teacher_timetable_controller.dart';
import 'package:ramyaedu_app/modules/teacher_panel/models/teacher_portal_models.dart';
import 'package:ramyaedu_app/modules/teacher_panel/views/teacher_attendance_page.dart';
import 'package:ramyaedu_app/modules/teacher_panel/views/teacher_classes_page.dart';
import 'package:ramyaedu_app/modules/teacher_panel/views/teacher_dashboard_home.dart';
import 'package:ramyaedu_app/modules/teacher_panel/views/teacher_exams_page.dart';
import 'package:ramyaedu_app/modules/teacher_panel/views/teacher_layout.dart';
import 'package:ramyaedu_app/modules/teacher_panel/views/teacher_notices_page.dart';
import 'package:ramyaedu_app/modules/teacher_panel/views/teacher_profile_page.dart';
import 'package:ramyaedu_app/modules/teacher_panel/views/teacher_timetable_page.dart';
import 'package:ramyaedu_app/modules/timetable/controllers/timetable_controller.dart';
import 'package:ramyaedu_app/modules/timetable/views/timetable_page.dart';
import 'package:ramyaedu_app/modules/transport/controllers/transport_controller.dart';
import 'package:ramyaedu_app/modules/transport/views/transport_page.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    Get.reset();
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('StudentHome renders summary cards, search/status filters & table',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final ctrl = Get.put(StudentController(autoFetch: false));
    ctrl.students.addAll([
      const StudentModel(
        id: 'stu-1',
        name: 'Aarav Sharma',
        admissionNo: 'RE-101',
        className: 'Class 10',
        section: 'A',
        phone: '9876543210',
        status: 'Active',
      ),
      const StudentModel(
        id: 'stu-2',
        name: 'Meera Joshi',
        admissionNo: 'RE-102',
        className: 'Class 9',
        section: 'B',
        phone: '9876500001',
        status: 'Inactive',
      ),
    ]);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: StudentHome()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Student Management'), findsOneWidget);
    expect(find.text('Total Students'), findsOneWidget);
    expect(find.text('Aarav Sharma'), findsOneWidget);
    expect(find.text('Meera Joshi'), findsOneWidget);

    ctrl.filterByStatus('Active');
    await tester.pumpAndSettle();
    expect(find.text('Aarav Sharma'), findsOneWidget);
    expect(find.text('Meera Joshi'), findsNothing);

    ctrl.filterByStatus('All');
    ctrl.search('re-102');
    await tester.pumpAndSettle();
    expect(find.text('Meera Joshi'), findsOneWidget);
    expect(find.text('Aarav Sharma'), findsNothing);
  });

  testWidgets('GoogleDrivePage and SchoolDocumentsPage render clean empty states',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final driveCtrl = Get.put(GoogleDriveController(autoLoad: false));
    driveCtrl.driveStatus.value = const GoogleDriveStatusModel(
      connected: true,
      accountEmail: 'school@example.com',
    );

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: GoogleDrivePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Google Drive Connected'), findsOneWidget);
    expect(find.textContaining('school@example.com'), findsOneWidget);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: SchoolDocumentsPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('School Documents'), findsOneWidget);
    expect(find.text('Upload Document'), findsOneWidget);
  });

  testWidgets('All School Admin modules render clean states without crashing',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Get.put(DashboardController(autoFetch: false));
    Get.put(StudentController(autoFetch: false));
    Get.put(TeachersController(autoFetch: false));
    Get.put(ClassesController(autoFetch: false));
    Get.put(AttendanceController(autoFetch: false));
    Get.put(FeesController(autoFetch: false));
    Get.put(ExaminationsController(autoFetch: false));
    Get.put(TimetableController(autoFetch: false));
    Get.put(TransportController(autoFetch: false));
    Get.put(LibraryController(autoFetch: false));
    Get.put(NoticesController(autoFetch: false));
    Get.put(CommunicationController(autoFetch: false));
    Get.put(SchoolSettingsController(autoFetch: false));

    final pages = <(Widget, String)>[
      (const DashboardHome(), 'Dashboard Overview'),
      (const TeachersPage(), 'Teachers & Staff'),
      (const ClassesPage(), 'Classes & Subjects'),
      (const AttendancePage(), 'Attendance'),
      (const FeesPage(), 'Fees & Payments'),
      (const ExaminationsPage(), 'Examinations & Results'),
      (const TimetablePage(), 'Timetable'),
      (const TransportPage(), 'Transport'),
      (const LibraryPage(), 'Library'),
      (const NoticesPage(), 'Notice Board'),
      (const CommunicationPage(), 'Communication'),
      (const SchoolSettingsPage(), 'School Settings'),
    ];

    for (final (widget, heading) in pages) {
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(body: widget),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(heading), findsWidgets);
    }
  });

  testWidgets('StudentAdmissionForm supports school classes dropdown & custom entry',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final classesCtrl = Get.put(ClassesController(autoFetch: false));
    classesCtrl.items.add(
      const SchoolClassModel(
        id: 'cls-1',
        className: 'Class 11 Bio',
        section: 'Rose',
      ),
    );
    Get.put(StudentController(autoFetch: false));

    final addCtrl = Get.put(AddStudentController(autoFetchClasses: false));

    expect(addCtrl.availableClasses, contains('Class 11 Bio'));
    expect(addCtrl.availableClasses, contains('Nursery'));

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: StudentAdmissionForm(controllerOverride: addCtrl),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Student Admission'), findsOneWidget);
    expect(find.text('Class *'), findsOneWidget);
    expect(find.text('Section *'), findsOneWidget);

    addCtrl.enableCustomClass();
    addCtrl.customClassCtrl.text = 'Class 12 Humanities';
    addCtrl.enableCustomSection();
    addCtrl.customSectionCtrl.text = 'Mercury';
    await tester.pumpAndSettle();

    expect(find.text('Custom Class *'), findsOneWidget);
    expect(find.text('Custom Section *'), findsOneWidget);
    expect(addCtrl.effectiveClassName, 'Class 12 Humanities');
    expect(addCtrl.effectiveSection, 'Mercury');
  });

  testWidgets('All Super Admin modules render clean states without crashing',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Get.put(SuperAdminLayoutController());
    Get.put(SuperAdminDashboardController(autoFetch: false));
    Get.put(SubscriptionsController(autoFetch: false));
    Get.put(LicensesController(autoFetch: false));
    Get.put(PaymentsController(autoFetch: false));
    Get.put(AnalyticsController(autoFetch: false));
    Get.put(SupportTicketsController(autoFetch: false));
    Get.put(PlatformSettingsController(autoFetch: false));

    final superPages = <(Widget, String)>[
      (const SuperAdminDashboardHome(), 'Super Admin Dashboard'),
      (const SubscriptionsPage(), 'Subscription Management'),
      (const LicensesPage(), 'License Management'),
      (const PaymentsPage(), 'Payment Management'),
      (const ReportsAnalyticsPage(), 'Reports & Analytics'),
      (const SupportTicketsPage(), 'Support Tickets'),
      (const PlatformSettingsPage(), 'Platform Settings'),
    ];

    for (final (widget, heading) in superPages) {
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(body: widget),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(heading), findsWidgets);
    }
  });

  test('Super Admin JSON models parse cleanly', () {
    final sub = SubscriptionItemModel.fromJson({
      'id': 'sub-1',
      'schoolId': 'SCH-01',
      'schoolName': 'Ramya Public School',
      'planName': 'Annual Base Package',
      'amount': 14999,
      'currency': 'INR',
      'billingCycle': 'Annual',
      'startDate': '2026-12-01',
      'expiryDate': '2027-11-30',
      'status': 'Active',
      'autoRenew': true,
    });
    expect(sub.schoolId, 'SCH-01');
    expect(sub.autoRenew, true);

    final lic = LicenseItemModel.fromJson({
      'id': 'lic-1',
      'schoolId': 'SCH-01',
      'schoolName': 'Ramya Public School',
      'planName': 'Annual Base Package',
      'licenseKey': 'RAMYA-SCH01-2026-ABCDEF12',
      'expiryDate': '2027-11-30',
      'maxHosts': 2,
      'status': 'Active',
    });
    expect(lic.maxHosts, 2);

    final pay = PaymentRecordModel.fromJson({
      'id': 'pay-1',
      'schoolId': 'SCH-01',
      'schoolName': 'Ramya Public School',
      'planName': 'Annual Base Package',
      'amount': 14999,
      'currency': 'INR',
      'paymentMethod': 'Razorpay',
      'status': 'Paid',
    });
    expect(pay.amount, 14999.0);

    final tkt = SupportTicketModel.fromJson({
      'id': 'tkt-1',
      'schoolId': 'SCH-01',
      'schoolName': 'Ramya Public School',
      'subject': 'Drive help',
      'description': 'Need consent assistance.',
      'category': 'Google Drive',
      'priority': 'High',
      'status': 'Open',
    });
    expect(tkt.priority, 'High');

    final analytics = PlatformAnalyticsModel.fromJson({
      'totalSchools': 5,
      'schoolStatus': {'active': 4, 'inactive': 1},
      'revenueSummary': {
        'paidAmount': 50000,
        'pendingAmount': 10000,
        'paidCount': 3,
        'pendingCount': 1,
        'failedCount': 0,
      },
    });
    expect(analytics.activeSchools, 4);
    expect(analytics.paidRevenue, 50000.0);
  });

  testWidgets('SchoolAdminLayout & SuperAdminLayout open/close mobile drawer on menu tap',
      (tester) async {
    tester.view.physicalSize = const Size(480, 820);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Get.put(DashboardController(autoFetch: false));
    Get.put(LibraryController(autoFetch: false));

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: const SchoolAdminLayout(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    expect(find.text('Library'), findsOneWidget);
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(find.text('Add Book'), findsOneWidget);

    Get.reset();
    Get.put(SuperAdminLayoutController());
    Get.put(SuperAdminDashboardController(autoFetch: false));
    Get.put(SubscriptionsController(autoFetch: false));

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: const SuperAdminLayout(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    expect(find.text('Subscriptions'), findsWidgets);

    Get.reset();
    Get.put(TeacherLayoutController());
    Get.put(TeacherDashboardController(autoFetch: false));
    Get.put(TeacherClassesController(autoFetch: false));
    Get.put(TeacherNoticesController(autoFetch: false));

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: const TeacherLayout(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    expect(find.text('Notices'), findsOneWidget);
    await tester.tap(find.text('Notices'));
    await tester.pumpAndSettle();
    expect(find.text('Notice Board'), findsOneWidget);
  });

  testWidgets('All Teacher Panel modules render clean states without crashing',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Get.put(TeacherLayoutController());
    Get.put(TeacherDashboardController(autoFetch: false));
    Get.put(TeacherClassesController(autoFetch: false));
    Get.put(TeacherAttendanceController(autoFetch: false));
    Get.put(TeacherExamsController(autoFetch: false));
    Get.put(TeacherTimetableController(autoFetch: false));
    Get.put(TeacherNoticesController(autoFetch: false));

    final teacherPages = <(Widget, String)>[
      (const TeacherDashboardHome(), 'Teacher Dashboard'),
      (const TeacherClassesPage(), 'Classes & Students'),
      (const TeacherAttendancePage(), 'Mark Attendance'),
      (const TeacherExamsPage(), 'Exams & Marks'),
      (const TeacherTimetablePage(), 'Timetable'),
      (const TeacherNoticesPage(), 'Notice Board'),
      (const TeacherProfilePage(), 'My Profile'),
    ];

    for (final (widget, heading) in teacherPages) {
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(body: widget),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(heading), findsWidgets);
    }
  });

  test('TeacherDashboardModel & StaffMemberModel login fields parse cleanly',
      () {
    final staff = StaffMemberModel.fromJson({
      'id': 'stf-1',
      'employeeId': 'TCH-01',
      'name': 'Kavita Rao',
      'roleCategory': 'Teacher',
      'subjectOrDepartment': 'Mathematics',
      'phone': '9876543210',
      'email': 'kavita@school.com',
      'hasLogin': true,
      'authUid': 'uid-123',
    });
    expect(staff.hasLogin, true);
    expect(
      staff.toPayload(createLogin: true, password: 'Password@123')['createLogin'],
      true,
    );

    final dash = TeacherDashboardModel.fromJson({
      'teacher': {
        'name': 'Kavita Rao',
        'email': 'kavita@school.com',
        'employeeId': 'TCH-01',
        'subjectOrDepartment': 'Mathematics',
      },
      'school': {
        'schoolId': 'RAMYA-01',
        'name': 'Ramya Public School',
        'schoolCode': 'RAMYA-01',
      },
      'totalClasses': 6,
      'assignedClasses': 2,
      'totalStudents': 180,
      'markedAttendanceToday': 30,
      'presentToday': 27,
      'attendancePercent': 90.0,
      'totalExams': 3,
      'myTimetableCount': 12,
      'recentNotices': [],
    });
    expect(dash.teacherName, 'Kavita Rao');
    expect(dash.assignedClasses, 2);
    expect(dash.attendancePercent, 90.0);
  });

  testWidgets('All Student Panel modules & mobile drawer render cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Get.put(StudentLayoutController());
    Get.put(StudentPortalDashboardController(autoFetch: false));
    Get.put(StudentPortalAttendanceController(autoFetch: false));
    Get.put(StudentPortalFeesController(autoFetch: false));
    Get.put(StudentPortalResultsController(autoFetch: false));
    Get.put(StudentPortalTimetableController(autoFetch: false));
    Get.put(StudentPortalNoticesController(autoFetch: false));

    final studentPages = <(Widget, String)>[
      (const StudentDashboardHome(), 'Student Dashboard'),
      (const StudentAttendancePage(), 'My Attendance'),
      (const StudentFeesPage(), 'Fee Invoices'),
      (const StudentResultsPage(), 'Exam Results'),
      (const StudentTimetablePage(), 'Class Timetable'),
      (const StudentNoticesPage(), 'Notice Board'),
      (const StudentProfilePage(), 'My Profile'),
    ];

    for (final (widget, heading) in studentPages) {
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(body: widget),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(heading), findsWidgets);
    }

    tester.view.physicalSize = const Size(480, 820);
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: const StudentLayout(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.text('Exam Results'), findsWidgets);
    await tester.tap(find.text('Exam Results').last);
    await tester.pumpAndSettle();
    expect(find.text('No examinations published yet'), findsOneWidget);
  });

  test('StudentPortalDashboardModel & StudentModel login fields parse cleanly',
      () {
    final stu = StudentModel.fromJson({
      'id': 'stu-1',
      'name': 'Riya Singh',
      'admissionNo': 'RE-501',
      'className': 'Class 9',
      'section': 'A',
      'phone': '9876543210',
      'email': 'riya@school.com',
      'hasLogin': true,
      'authUid': 'uid-stu-1',
    });
    expect(stu.hasLogin, true);
    expect(stu.authUid, 'uid-stu-1');

    final portalDash = StudentPortalDashboardModel.fromJson({
      'student': {
        'name': 'Riya Singh',
        'email': 'riya@school.com',
        'admissionNo': 'RE-501',
        'className': 'Class 9',
        'section': 'A',
      },
      'school': {
        'schoolId': 'RAMYA-01',
        'name': 'Ramya Public School',
        'schoolCode': 'RAMYA-01',
      },
      'attendancePercent': 92.5,
      'presentDays': 37,
      'totalMarkedDays': 40,
      'pendingFeesAmount': 2500,
      'paidFeesAmount': 12500,
      'examsCount': 4,
      'timetableCount': 18,
      'recentNotices': [],
    });
    expect(portalDash.studentName, 'Riya Singh');
    expect(portalDash.attendancePercent, 92.5);
    expect(portalDash.pendingFeesAmount, 2500.0);
  });

  testWidgets('All Parent Panel modules & mobile drawer render cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Get.put(ParentLayoutController());
    Get.put(ParentPortalDashboardController(autoFetch: false));
    Get.put(ParentPortalAttendanceController(autoFetch: false));
    Get.put(ParentPortalFeesController(autoFetch: false));
    Get.put(ParentPortalResultsController(autoFetch: false));
    Get.put(ParentPortalNoticesController(autoFetch: false));

    final parentPages = <(Widget, String)>[
      (const ParentDashboardHome(), 'Parent Dashboard'),
      (const ParentAttendancePage(), 'Child Attendance'),
      (const ParentFeesPage(), 'Fee Invoices'),
      (const ParentResultsPage(), 'Exam Results'),
      (const ParentNoticesPage(), 'Notices & Updates'),
      (const ParentProfilePage(), 'My Profile'),
    ];

    for (final (widget, heading) in parentPages) {
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(body: widget),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(heading), findsWidgets);
    }

    tester.view.physicalSize = const Size(480, 820);
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: const ParentLayout(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.text('Fee Invoices'), findsWidgets);
    await tester.tap(find.text('Fee Invoices').last);
    await tester.pumpAndSettle();
    expect(find.text('No fee invoices assigned'), findsOneWidget);
  });

  test('ParentPortalDashboardModel & StudentModel parent login parse cleanly',
      () {
    final stu = StudentModel.fromJson({
      'id': 'stu-1',
      'name': 'Riya Singh',
      'admissionNo': 'RE-501',
      'className': 'Class 9',
      'section': 'A',
      'phone': '9876543210',
      'hasParentLogin': true,
      'parentAuthUid': 'p-uid-1',
      'parentLoginEmail': 'parent@gmail.com',
    });
    expect(stu.hasParentLogin, true);
    expect(stu.parentLoginEmail, 'parent@gmail.com');

    final parentDash = ParentPortalDashboardModel.fromJson({
      'parent': {'name': 'Rajesh Singh', 'email': 'parent@gmail.com'},
      'school': {
        'schoolId': 'RAMYA-01',
        'name': 'Ramya Public School',
        'schoolCode': 'RAMYA-01',
      },
      'children': [
        {
          'studentId': 'stu-1',
          'name': 'Riya Singh',
          'admissionNo': 'RE-501',
          'className': 'Class 9',
          'section': 'A',
        },
        {
          'studentId': 'stu-2',
          'name': 'Aman Singh',
          'admissionNo': 'RE-502',
          'className': 'Class 6',
          'section': 'B',
        },
      ],
      'selectedChild': {
        'studentId': 'stu-1',
        'name': 'Riya Singh',
        'admissionNo': 'RE-501',
        'className': 'Class 9',
        'section': 'A',
      },
      'attendancePercent': 95.0,
      'presentDays': 19,
      'totalMarkedDays': 20,
      'pendingFeesAmount': 0,
      'paidFeesAmount': 15000,
      'examsCount': 2,
      'recentNotices': [],
      'recentCommunications': [],
    });
    expect(parentDash.children.length, 2);
    expect(parentDash.selectedChild?.name, 'Riya Singh');
    expect(parentDash.attendancePercent, 95.0);
  });

  test('Student, Branding, Library, Notice & Communication JSON roundtrips',
      () {
    final student = StudentModel.fromJson({
      'id': 'doc-1',
      'name': 'Rohan Verma',
      'admissionNo': 'RE-200',
      'className': 'Class 8',
      'section': 'C',
      'phone': '9123456789',
      'status': 'Active',
      'photoFileId': 'drive-photo-1',
      'birthCertificateFileId': 'drive-cert-1',
      'birthCertificateName': 'birth.pdf',
      'birthCertificateExtension': 'pdf',
    });

    expect(student.id, 'doc-1');
    expect(student.photoFileId, 'drive-photo-1');
    expect(student.birthCertificateExtension, 'pdf');
    expect(student.toApiPayload()['admissionNo'], 'RE-200');

    final branding = SchoolBrandingModel.fromJson({
      'logo': {
        'type': 'logo',
        'fileId': 'logo-123',
        'name': 'logo.png',
        'mimeType': 'image/png',
      },
      'banner': null,
    });
    expect(branding.logo?.fileId, 'logo-123');
    expect(branding.banner, isNull);

    final book = LibraryBookModel.fromJson({
      'id': 'bk-1',
      'title': 'Physics Vol 1',
      'author': 'H.C. Verma',
      'isbn': '978-8177091878',
      'category': 'Science',
      'totalCopies': 12,
      'availableCopies': 10,
      'issuedTo': 'Aarav',
    });
    expect(book.totalCopies, 12);
    expect(book.availableCopies, 10);

    final notice = NoticeItemModel.fromJson({
      'id': 'nt-1',
      'title': 'Annual Sports Day',
      'description': 'Scheduled on 22 December.',
      'audience': 'Parents',
      'priority': 'Important',
      'createdAt': '2026-12-14T00:00:00Z',
    });
    expect(notice.priority, 'Important');

    final msg = CommunicationMessageModel.fromJson({
      'id': 'cm-1',
      'recipientGroup': 'Class Specific',
      'channel': 'Announcement',
      'targetClass': 'Grade 8-A',
      'subject': 'PTM Reminder',
      'message': 'Please attend PTM on Saturday.',
      'sentAt': '2026-12-14T01:00:00Z',
    });
    expect(msg.targetClass, 'Grade 8-A');
  });

  testWidgets('All Non-Teaching Staff portal modules & mobile drawer render cleanly',
      (tester) async {
    tester.view.physicalSize = const Size(480, 820);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Get.put(StaffLayoutController());
    Get.put(StaffPortalDashboardController(autoFetch: false));
    Get.put(StaffTransportController(autoFetch: false));
    Get.put(StaffLibraryController(autoFetch: false));
    Get.put(StaffFeesController(autoFetch: false));
    Get.put(StaffNoticesDirectoryController(autoFetch: false));

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: const StaffLayout(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Active Bus Routes'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    expect(find.text('STAFF PORTAL'), findsOneWidget);
    await tester.tap(find.text('Library Desk'));
    await tester.pumpAndSettle();
    expect(find.text('Add Book'), findsOneWidget);

    for (final (widget, heading) in <(Widget, String)>[
      (const StaffTransportPage(), 'Transport Desk'),
      (const StaffLibraryPage(), 'Library Desk'),
      (const StaffFeesPage(), 'Fee Counter'),
      (const StaffNoticesPage(), 'Notices & Staff Directory'),
      (const StaffProfilePage(), 'My Profile'),
    ]) {
      await tester.pumpWidget(
        GetMaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(body: widget),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(heading), findsWidgets);
    }
  });

  test('StaffPortalDashboardModel parses summary and staff profile cleanly', () {
    final model = StaffPortalDashboardModel.fromJson({
      'schoolName': 'Ramya Public School',
      'staffProfile': {
        'uid': 'staff-uid-1',
        'staffId': 'stf-1',
        'name': 'Ramesh Kumar',
        'email': 'ramesh@ramyaedu.in',
        'phone': '9876543210',
        'employeeId': 'EMP-201',
        'subjectOrDepartment': 'Accounts & Library',
        'roleCategory': 'Non-Teaching Staff',
      },
      'summary': {
        'totalRoutes': 6,
        'activeRoutes': 5,
        'maintenanceRoutes': 1,
        'totalBookTitles': 120,
        'totalBookCopies': 450,
        'availableBookCopies': 390,
        'pendingInvoices': 14,
        'pendingFeeBalance': 42000,
        'totalStaffCount': 22,
        'noticesCount': 2,
      },
      'recentNotices': [],
    });
    expect(model.schoolName, 'Ramya Public School');
    expect(model.profile.employeeId, 'EMP-201');
    expect(model.activeRoutes, 5);
    expect(model.availableBookCopies, 390);
    expect(model.pendingFeeBalance, 42000.0);
  });

  test('GoogleDriveController.connectDirectly launches Google OAuth URL directly',
      () async {
    final repo = _FakeDriveRepo();
    final ctrl = GoogleDriveController(repository: repo, autoLoad: false);
    Uri? launchedUri;
    final ok = await ctrl.connectDirectly(
      launcherOverride: (uri) async {
        launchedUri = uri;
        return true;
      },
    );
    ctrl.onClose();
    expect(ok, isTrue);
    expect(
      launchedUri?.toString(),
      'https://accounts.google.com/o/oauth2/v2/auth?state=abc',
    );
  });

  testWidgets(
      'AttendancePage shows teacher-marked records, date-wise history & CSV export',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final stuCtrl = Get.put(StudentController(autoFetch: false));
    stuCtrl.students.add(
      const StudentModel(
        id: 'stu-9',
        name: 'Ramya',
        admissionNo: '4521',
        className: 'Nursery',
        section: 'A',
        phone: '9876543210',
        status: 'Active',
      ),
    );

    final attCtrl = Get.put(AttendanceController(autoFetch: false));
    attCtrl.selectedDate.value = '2026-12-30';
    final sheet = AttendanceSheetModel.fromJson({
      'id': '2026-12-30_nursery_a',
      'date': '2026-12-30',
      'className': 'Nursery',
      'section': 'A',
      'markedByUid': 'tch-1',
      'markedByName': 'Kavita Rao',
      'markedByRole': 'teacher',
      'updatedAt': '2026-12-30T09:10:00.000Z',
      'records': [
        {
          'studentId': 'stu-9',
          'studentName': 'Ramya',
          'admissionNo': '4521',
          'status': 'Absent',
        },
      ],
    });
    attCtrl.recentSheets.add(sheet);
    attCtrl.historySheets.add(sheet);
    attCtrl.draftStatuses['stu-9'] = 'Absent';
    attCtrl.savedRecordKeys.add('stu-9');

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: AttendancePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Teacher: Kavita Rao'), findsOneWidget);
    expect(find.text('Saved: Absent'), findsOneWidget);
    expect(find.text('Download Report'), findsOneWidget);

    await tester.tap(find.text('Date-Wise Sheets & Reports'));
    await tester.pumpAndSettle();

    expect(find.text('Date-Wise Attendance Lookup & CSV Export'), findsOneWidget);
    expect(find.text('2026-12-30'), findsOneWidget);
    expect(find.text('Absent: 1'), findsOneWidget);

    final csvString = utf8.decode(AttendanceSheetModel.buildCsvBytes([sheet]));
    expect(csvString, contains('"2026-12-30","Nursery","A","4521","Ramya","Absent","Kavita Rao","Teacher"'));
  });

  testWidgets(
      'SubscriptionsPage filters, searches, and renders Renew/Edit workflows',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final subCtrl = Get.put(SubscriptionsController(autoFetch: false));
    subCtrl.items.addAll([
      SubscriptionItemModel.fromJson({
        'id': 'sub-101',
        'schoolId': 'RAMYA-01',
        'schoolName': 'Ramya Public School',
        'planName': 'Annual Base Package',
        'amount': 14999,
        'currency': 'INR',
        'billingCycle': 'Annual',
        'startDate': '2026-12-01',
        'expiryDate': '2027-11-30',
        'status': 'Active',
        'autoRenew': true,
      }),
      SubscriptionItemModel.fromJson({
        'id': 'sub-102',
        'schoolId': 'BLUE-02',
        'schoolName': 'Bluebell Academy',
        'planName': 'Trial Plan',
        'amount': 0,
        'currency': 'INR',
        'billingCycle': 'Monthly',
        'startDate': '2026-12-01',
        'expiryDate': '2026-12-15',
        'status': 'Expired',
      }),
    ]);

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        home: const Scaffold(body: SubscriptionsPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Subscription Management'), findsOneWidget);
    expect(find.text('Ramya Public School (RAMYA-01)'), findsOneWidget);
    expect(find.text('Bluebell Academy (BLUE-02)'), findsOneWidget);
    expect(find.text('Renew'), findsNWidgets(2));

    await tester.tap(find.widgetWithText(ChoiceChip, 'Expired'));
    await tester.pumpAndSettle();
    expect(find.text('Bluebell Academy (BLUE-02)'), findsOneWidget);
    expect(find.text('Ramya Public School (RAMYA-01)'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Renew').first);
    await tester.tap(find.text('Renew').first);
    await tester.pumpAndSettle();
    expect(
      find.text('Renew Subscription • Ramya Public School'),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Assign Subscription'));
    await tester.pumpAndSettle();
    expect(find.text('Assign School Subscription'), findsOneWidget);
    expect(find.text('Custom Read-Only Grace Days (Optional)'), findsOneWidget);
    expect(find.text('Create Subscription'), findsOneWidget);

    final access = SubscriptionAccessInfo.fromJson({
      'accessMode': 'read_only',
      'reasonCode': 'SUBSCRIPTION_READ_ONLY',
      'message': 'Subscription expired. Read-Only grace active.',
      'expiryDate': '2026-12-20',
      'readOnlyEndsOn': '2027-01-04',
      'graceDaysTotal': 15,
      'graceDaysRemaining': 4,
    });
    expect(access.isReadOnly, isTrue);
    expect(access.graceDaysTotal, 15);
    expect(access.graceDaysRemaining, 4);
  });
}

class _FakeDriveRepo extends GoogleDriveRepository {
  @override
  Future<String> getConnectUrl() async =>
      'https://accounts.google.com/o/oauth2/v2/auth?state=abc';
}

import 'package:ramyaedu_app/modules/student_panel/models/student_portal_models.dart';

class StaffPortalProfile {
  final String uid;
  final String staffId;
  final String name;
  final String email;
  final String phone;
  final String employeeId;
  final String subjectOrDepartment;
  final String roleCategory;

  const StaffPortalProfile({
    this.uid = '',
    this.staffId = '',
    this.name = '',
    this.email = '',
    this.phone = '',
    this.employeeId = '',
    this.subjectOrDepartment = '',
    this.roleCategory = 'Non-Teaching Staff',
  });

  factory StaffPortalProfile.fromJson(Map<String, dynamic> json) {
    return StaffPortalProfile(
      uid: (json['uid'] ?? '').toString(),
      staffId: (json['staffId'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      employeeId: (json['employeeId'] ?? '').toString(),
      subjectOrDepartment: (json['subjectOrDepartment'] ?? '').toString(),
      roleCategory: (json['roleCategory'] ?? 'Non-Teaching Staff').toString(),
    );
  }
}

class StaffDirectoryEntry {
  final String id;
  final String name;
  final String employeeId;
  final String roleCategory;
  final String subjectOrDepartment;
  final String phone;
  final String status;

  const StaffDirectoryEntry({
    required this.id,
    required this.name,
    required this.employeeId,
    required this.roleCategory,
    required this.subjectOrDepartment,
    required this.phone,
    this.status = 'Active',
  });

  factory StaffDirectoryEntry.fromJson(Map<String, dynamic> json) {
    return StaffDirectoryEntry(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      employeeId: (json['employeeId'] ?? '').toString(),
      roleCategory: (json['roleCategory'] ?? '').toString(),
      subjectOrDepartment: (json['subjectOrDepartment'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      status: (json['status'] ?? 'Active').toString(),
    );
  }
}

class StaffPortalDashboardModel {
  final String schoolName;
  final StaffPortalProfile profile;
  final int totalRoutes;
  final int activeRoutes;
  final int maintenanceRoutes;
  final int totalBookTitles;
  final int totalBookCopies;
  final int availableBookCopies;
  final int pendingInvoices;
  final double pendingFeeBalance;
  final int totalStaffCount;
  final int noticesCount;
  final List<StudentPortalNoticeItem> recentNotices;

  const StaffPortalDashboardModel({
    this.schoolName = '',
    this.profile = const StaffPortalProfile(),
    this.totalRoutes = 0,
    this.activeRoutes = 0,
    this.maintenanceRoutes = 0,
    this.totalBookTitles = 0,
    this.totalBookCopies = 0,
    this.availableBookCopies = 0,
    this.pendingInvoices = 0,
    this.pendingFeeBalance = 0,
    this.totalStaffCount = 0,
    this.noticesCount = 0,
    this.recentNotices = const [],
  });

  factory StaffPortalDashboardModel.fromJson(Map<String, dynamic> json) {
    final summary = (json['summary'] as Map?) ?? const {};
    final noticesRaw = (json['recentNotices'] as List?) ?? const [];

    return StaffPortalDashboardModel(
      schoolName: (json['schoolName'] ?? '').toString(),
      profile: StaffPortalProfile.fromJson(
        Map<String, dynamic>.from((json['staffProfile'] as Map?) ?? const {}),
      ),
      totalRoutes: int.tryParse('${summary['totalRoutes'] ?? 0}') ?? 0,
      activeRoutes: int.tryParse('${summary['activeRoutes'] ?? 0}') ?? 0,
      maintenanceRoutes:
          int.tryParse('${summary['maintenanceRoutes'] ?? 0}') ?? 0,
      totalBookTitles: int.tryParse('${summary['totalBookTitles'] ?? 0}') ?? 0,
      totalBookCopies: int.tryParse('${summary['totalBookCopies'] ?? 0}') ?? 0,
      availableBookCopies:
          int.tryParse('${summary['availableBookCopies'] ?? 0}') ?? 0,
      pendingInvoices: int.tryParse('${summary['pendingInvoices'] ?? 0}') ?? 0,
      pendingFeeBalance:
          (summary['pendingFeeBalance'] as num?)?.toDouble() ?? 0,
      totalStaffCount: int.tryParse('${summary['totalStaffCount'] ?? 0}') ?? 0,
      noticesCount: int.tryParse('${summary['noticesCount'] ?? 0}') ?? 0,
      recentNotices: noticesRaw
          .whereType<Map>()
          .map(
            (e) =>
                StudentPortalNoticeItem.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
    );
  }
}

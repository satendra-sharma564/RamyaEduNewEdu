import 'package:ramyaedu_app/modules/student_panel/models/student_portal_models.dart';

class ParentChildInfo {
  final String studentId;
  final String name;
  final String admissionNo;
  final String className;
  final String section;

  const ParentChildInfo({
    required this.studentId,
    required this.name,
    required this.admissionNo,
    required this.className,
    required this.section,
  });

  factory ParentChildInfo.fromJson(Map<String, dynamic> json) {
    return ParentChildInfo(
      studentId: (json['studentId'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      admissionNo: (json['admissionNo'] ?? '').toString(),
      className: (json['className'] ?? '').toString(),
      section: (json['section'] ?? '').toString(),
    );
  }
}

class ParentCommunicationItem {
  final String id;
  final String subject;
  final String message;
  final String recipientGroup;
  final String channel;
  final String targetClass;
  final String sentAt;

  const ParentCommunicationItem({
    required this.id,
    required this.subject,
    required this.message,
    required this.recipientGroup,
    required this.channel,
    required this.targetClass,
    required this.sentAt,
  });

  factory ParentCommunicationItem.fromJson(Map<String, dynamic> json) {
    return ParentCommunicationItem(
      id: (json['id'] ?? '').toString(),
      subject: (json['subject'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      recipientGroup: (json['recipientGroup'] ?? '').toString(),
      channel: (json['channel'] ?? 'In-App').toString(),
      targetClass: (json['targetClass'] ?? '').toString(),
      sentAt: (json['sentAt'] ?? '').toString(),
    );
  }
}

class ParentPortalDashboardModel {
  final String parentName;
  final String parentEmail;
  final String schoolId;
  final String schoolName;
  final String schoolCode;
  final String schoolPhone;
  final List<ParentChildInfo> children;
  final ParentChildInfo? selectedChild;
  final double attendancePercent;
  final int presentDays;
  final int totalMarkedDays;
  final double pendingFeesAmount;
  final double paidFeesAmount;
  final int examsCount;
  final List<StudentPortalNoticeItem> recentNotices;
  final List<ParentCommunicationItem> recentCommunications;

  const ParentPortalDashboardModel({
    this.parentName = '',
    this.parentEmail = '',
    this.schoolId = '',
    this.schoolName = '',
    this.schoolCode = '',
    this.schoolPhone = '',
    this.children = const [],
    this.selectedChild,
    this.attendancePercent = 0,
    this.presentDays = 0,
    this.totalMarkedDays = 0,
    this.pendingFeesAmount = 0,
    this.paidFeesAmount = 0,
    this.examsCount = 0,
    this.recentNotices = const [],
    this.recentCommunications = const [],
  });

  factory ParentPortalDashboardModel.fromJson(Map<String, dynamic> json) {
    final p = (json['parent'] as Map?) ?? const {};
    final s = (json['school'] as Map?) ?? const {};
    final rawChildren = (json['children'] as List?) ?? const [];
    final rawSelected = json['selectedChild'] as Map?;
    final rawNotices = (json['recentNotices'] as List?) ?? const [];
    final rawComms = (json['recentCommunications'] as List?) ?? const [];

    return ParentPortalDashboardModel(
      parentName: (p['name'] ?? '').toString(),
      parentEmail: (p['email'] ?? '').toString(),
      schoolId: (s['schoolId'] ?? '').toString(),
      schoolName: (s['name'] ?? '').toString(),
      schoolCode: (s['schoolCode'] ?? '').toString(),
      schoolPhone: (s['phone'] ?? '').toString(),
      children: rawChildren
          .whereType<Map>()
          .map((e) => ParentChildInfo.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      selectedChild: rawSelected != null
          ? ParentChildInfo.fromJson(Map<String, dynamic>.from(rawSelected))
          : null,
      attendancePercent:
          (json['attendancePercent'] as num?)?.toDouble() ?? 0.0,
      presentDays: (json['presentDays'] as num?)?.toInt() ?? 0,
      totalMarkedDays: (json['totalMarkedDays'] as num?)?.toInt() ?? 0,
      pendingFeesAmount:
          (json['pendingFeesAmount'] as num?)?.toDouble() ?? 0.0,
      paidFeesAmount: (json['paidFeesAmount'] as num?)?.toDouble() ?? 0.0,
      examsCount: (json['examsCount'] as num?)?.toInt() ?? 0,
      recentNotices: rawNotices
          .whereType<Map>()
          .map(
            (e) => StudentPortalNoticeItem.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList(),
      recentCommunications: rawComms
          .whereType<Map>()
          .map(
            (e) => ParentCommunicationItem.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList(),
    );
  }
}

class StudentPortalNoticeItem {
  final String id;
  final String title;
  final String description;
  final String audience;
  final String priority;
  final String createdAt;

  const StudentPortalNoticeItem({
    required this.id,
    required this.title,
    required this.description,
    required this.audience,
    required this.priority,
    required this.createdAt,
  });

  factory StudentPortalNoticeItem.fromJson(Map<String, dynamic> json) {
    return StudentPortalNoticeItem(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      audience: (json['audience'] ?? 'All').toString(),
      priority: (json['priority'] ?? 'Normal').toString(),
      createdAt: (json['createdAt'] ?? '').toString(),
    );
  }
}

class StudentPortalDashboardModel {
  final String studentName;
  final String studentEmail;
  final String admissionNo;
  final String className;
  final String section;
  final String schoolId;
  final String schoolName;
  final String schoolCode;
  final double attendancePercent;
  final int presentDays;
  final int totalMarkedDays;
  final double pendingFeesAmount;
  final double paidFeesAmount;
  final int examsCount;
  final int timetableCount;
  final List<StudentPortalNoticeItem> recentNotices;

  const StudentPortalDashboardModel({
    this.studentName = '',
    this.studentEmail = '',
    this.admissionNo = '',
    this.className = '',
    this.section = '',
    this.schoolId = '',
    this.schoolName = '',
    this.schoolCode = '',
    this.attendancePercent = 0,
    this.presentDays = 0,
    this.totalMarkedDays = 0,
    this.pendingFeesAmount = 0,
    this.paidFeesAmount = 0,
    this.examsCount = 0,
    this.timetableCount = 0,
    this.recentNotices = const [],
  });

  factory StudentPortalDashboardModel.fromJson(Map<String, dynamic> json) {
    final stu = (json['student'] as Map?) ?? const {};
    final sch = (json['school'] as Map?) ?? const {};
    final rawNotices = (json['recentNotices'] as List?) ?? const [];

    return StudentPortalDashboardModel(
      studentName: (stu['name'] ?? '').toString(),
      studentEmail: (stu['email'] ?? '').toString(),
      admissionNo: (stu['admissionNo'] ?? '').toString(),
      className: (stu['className'] ?? '').toString(),
      section: (stu['section'] ?? '').toString(),
      schoolId: (sch['schoolId'] ?? '').toString(),
      schoolName: (sch['name'] ?? '').toString(),
      schoolCode: (sch['schoolCode'] ?? '').toString(),
      attendancePercent:
          (json['attendancePercent'] as num?)?.toDouble() ?? 0.0,
      presentDays: (json['presentDays'] as num?)?.toInt() ?? 0,
      totalMarkedDays: (json['totalMarkedDays'] as num?)?.toInt() ?? 0,
      pendingFeesAmount:
          (json['pendingFeesAmount'] as num?)?.toDouble() ?? 0.0,
      paidFeesAmount: (json['paidFeesAmount'] as num?)?.toDouble() ?? 0.0,
      examsCount: (json['examsCount'] as num?)?.toInt() ?? 0,
      timetableCount: (json['timetableCount'] as num?)?.toInt() ?? 0,
      recentNotices: rawNotices
          .whereType<Map>()
          .map(
            (e) => StudentPortalNoticeItem.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList(),
    );
  }
}

class StudentAttendanceEntryModel {
  final String id;
  final String date;
  final String className;
  final String section;
  final String status;

  const StudentAttendanceEntryModel({
    required this.id,
    required this.date,
    required this.className,
    required this.section,
    required this.status,
  });

  factory StudentAttendanceEntryModel.fromJson(Map<String, dynamic> json) {
    return StudentAttendanceEntryModel(
      id: (json['id'] ?? '').toString(),
      date: (json['date'] ?? '').toString(),
      className: (json['className'] ?? '').toString(),
      section: (json['section'] ?? '').toString(),
      status: (json['status'] ?? 'Present').toString(),
    );
  }
}

class StudentExamResultModel {
  final String id;
  final String examName;
  final String className;
  final String subject;
  final String examDate;
  final int maxMarks;
  final int passingMarks;
  final double? marksObtained;
  final String remarks;

  const StudentExamResultModel({
    required this.id,
    required this.examName,
    required this.className,
    required this.subject,
    required this.examDate,
    required this.maxMarks,
    required this.passingMarks,
    this.marksObtained,
    required this.remarks,
  });

  factory StudentExamResultModel.fromJson(Map<String, dynamic> json) {
    return StudentExamResultModel(
      id: (json['id'] ?? '').toString(),
      examName: (json['examName'] ?? '').toString(),
      className: (json['className'] ?? '').toString(),
      subject: (json['subject'] ?? '').toString(),
      examDate: (json['examDate'] ?? '').toString(),
      maxMarks: (json['maxMarks'] as num?)?.toInt() ?? 100,
      passingMarks: (json['passingMarks'] as num?)?.toInt() ?? 33,
      marksObtained: (json['marksObtained'] as num?)?.toDouble(),
      remarks: (json['remarks'] ?? 'Pending').toString(),
    );
  }
}

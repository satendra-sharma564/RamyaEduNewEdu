class TeacherNoticeSummary {
  final String id;
  final String title;
  final String description;
  final String audience;
  final String priority;
  final String createdAt;

  const TeacherNoticeSummary({
    required this.id,
    required this.title,
    required this.description,
    required this.audience,
    required this.priority,
    required this.createdAt,
  });

  factory TeacherNoticeSummary.fromJson(Map<String, dynamic> json) {
    return TeacherNoticeSummary(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      audience: (json['audience'] ?? 'All').toString(),
      priority: (json['priority'] ?? 'Normal').toString(),
      createdAt: (json['createdAt'] ?? '').toString(),
    );
  }
}

class TeacherDashboardModel {
  final String teacherName;
  final String teacherEmail;
  final String employeeId;
  final String subjectOrDepartment;
  final String schoolId;
  final String schoolName;
  final String schoolCode;
  final String schoolPhone;
  final String schoolEmail;
  final int totalClasses;
  final int assignedClasses;
  final int totalStudents;
  final int markedAttendanceToday;
  final int presentToday;
  final double attendancePercent;
  final int totalExams;
  final int myTimetableCount;
  final List<TeacherNoticeSummary> recentNotices;

  const TeacherDashboardModel({
    this.teacherName = '',
    this.teacherEmail = '',
    this.employeeId = '',
    this.subjectOrDepartment = '',
    this.schoolId = '',
    this.schoolName = '',
    this.schoolCode = '',
    this.schoolPhone = '',
    this.schoolEmail = '',
    this.totalClasses = 0,
    this.assignedClasses = 0,
    this.totalStudents = 0,
    this.markedAttendanceToday = 0,
    this.presentToday = 0,
    this.attendancePercent = 0,
    this.totalExams = 0,
    this.myTimetableCount = 0,
    this.recentNotices = const [],
  });

  factory TeacherDashboardModel.fromJson(Map<String, dynamic> json) {
    final t = (json['teacher'] as Map?) ?? const {};
    final s = (json['school'] as Map?) ?? const {};
    final rawNotices = (json['recentNotices'] as List?) ?? const [];

    return TeacherDashboardModel(
      teacherName: (t['name'] ?? '').toString(),
      teacherEmail: (t['email'] ?? '').toString(),
      employeeId: (t['employeeId'] ?? '').toString(),
      subjectOrDepartment: (t['subjectOrDepartment'] ?? '').toString(),
      schoolId: (s['schoolId'] ?? '').toString(),
      schoolName: (s['name'] ?? '').toString(),
      schoolCode: (s['schoolCode'] ?? '').toString(),
      schoolPhone: (s['phone'] ?? '').toString(),
      schoolEmail: (s['email'] ?? '').toString(),
      totalClasses: (json['totalClasses'] as num?)?.toInt() ?? 0,
      assignedClasses: (json['assignedClasses'] as num?)?.toInt() ?? 0,
      totalStudents: (json['totalStudents'] as num?)?.toInt() ?? 0,
      markedAttendanceToday:
          (json['markedAttendanceToday'] as num?)?.toInt() ?? 0,
      presentToday: (json['presentToday'] as num?)?.toInt() ?? 0,
      attendancePercent:
          (json['attendancePercent'] as num?)?.toDouble() ?? 0.0,
      totalExams: (json['totalExams'] as num?)?.toInt() ?? 0,
      myTimetableCount: (json['myTimetableCount'] as num?)?.toInt() ?? 0,
      recentNotices: rawNotices
          .whereType<Map>()
          .map(
            (e) =>
                TeacherNoticeSummary.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
    );
  }
}

class TeacherClassItem {
  final String id;
  final String className;
  final String section;
  final String classTeacherName;
  final List<String> subjects;
  final String roomNo;
  final int capacity;
  final bool assignedToMe;

  const TeacherClassItem({
    required this.id,
    required this.className,
    required this.section,
    this.classTeacherName = '',
    this.subjects = const [],
    this.roomNo = '',
    this.capacity = 40,
    this.assignedToMe = false,
  });

  factory TeacherClassItem.fromJson(Map<String, dynamic> json) {
    return TeacherClassItem(
      id: (json['id'] ?? '').toString(),
      className: (json['className'] ?? '').toString(),
      section: (json['section'] ?? '').toString(),
      classTeacherName: (json['classTeacherName'] ?? '').toString(),
      subjects: ((json['subjects'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      roomNo: (json['roomNo'] ?? '').toString(),
      capacity: (json['capacity'] as num?)?.toInt() ?? 40,
      assignedToMe: json['assignedToMe'] == true,
    );
  }
}

class TeacherStudentSummary {
  final String id;
  final String name;
  final String admissionNo;
  final String className;
  final String section;
  final String phone;
  final String status;

  const TeacherStudentSummary({
    required this.id,
    required this.name,
    required this.admissionNo,
    required this.className,
    required this.section,
    required this.phone,
    this.status = 'Active',
  });

  factory TeacherStudentSummary.fromJson(Map<String, dynamic> json) {
    return TeacherStudentSummary(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      admissionNo: (json['admissionNo'] ?? '').toString(),
      className: (json['className'] ?? '').toString(),
      section: (json['section'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      status: (json['status'] ?? 'Active').toString(),
    );
  }
}

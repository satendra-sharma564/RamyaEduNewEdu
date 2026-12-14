class AttendanceEntry {
  final String studentId;
  final String studentName;
  final String admissionNo;
  final String status;

  const AttendanceEntry({
    required this.studentId,
    required this.studentName,
    required this.admissionNo,
    this.status = 'Present',
  });

  factory AttendanceEntry.fromJson(Map<String, dynamic> json) {
    return AttendanceEntry(
      studentId: json['studentId']?.toString() ?? '',
      studentName: json['studentName']?.toString() ?? '',
      admissionNo: json['admissionNo']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Present',
    );
  }

  Map<String, dynamic> toPayload() => {
        'studentId': studentId,
        'studentName': studentName,
        'admissionNo': admissionNo,
        'status': status,
      };
}

class AttendanceSheetModel {
  final String id;
  final String date;
  final String className;
  final String section;
  final List<AttendanceEntry> records;

  const AttendanceSheetModel({
    required this.id,
    required this.date,
    required this.className,
    required this.section,
    required this.records,
  });

  factory AttendanceSheetModel.fromJson(Map<String, dynamic> json) {
    return AttendanceSheetModel(
      id: json['id']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      className: json['className']?.toString() ?? '',
      section: json['section']?.toString() ?? '',
      records: ((json['records'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => AttendanceEntry.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

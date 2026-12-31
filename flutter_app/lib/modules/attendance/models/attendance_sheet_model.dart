import 'dart:convert';
import 'dart:typed_data';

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
  final String markedByUid;
  final String markedByName;
  final String markedByRole;
  final String updatedAt;

  const AttendanceSheetModel({
    required this.id,
    required this.date,
    required this.className,
    required this.section,
    required this.records,
    this.markedByUid = '',
    this.markedByName = '',
    this.markedByRole = '',
    this.updatedAt = '',
  });

  int get presentCount =>
      records.where((r) => r.status == 'Present').length;
  int get absentCount => records.where((r) => r.status == 'Absent').length;
  int get lateCount => records.where((r) => r.status == 'Late').length;
  int get totalCount => records.length;

  String get markedByDisplay {
    final name = markedByName.trim();
    if (markedByRole == 'teacher') {
      return name.isNotEmpty ? 'Teacher: $name' : 'Marked by Teacher';
    }
    if (name.isNotEmpty) {
      return name;
    }
    return 'School Admin';
  }

  String get formattedUpdatedAt {
    if (updatedAt.trim().isEmpty) return '';
    final dt = DateTime.tryParse(updatedAt)?.toLocal();
    if (dt == null) return updatedAt;
    String p(int v) => v.toString().padLeft(2, '0');
    return '${dt.year}-${p(dt.month)}-${p(dt.day)} ${p(dt.hour)}:${p(dt.minute)}';
  }

  factory AttendanceSheetModel.fromJson(Map<String, dynamic> json) {
    final rawUpdated = json['updatedAt'];
    String parsedUpdated = '';
    if (rawUpdated is String) {
      parsedUpdated = rawUpdated;
    } else if (rawUpdated is Map && rawUpdated['_seconds'] != null) {
      final secs = int.tryParse(rawUpdated['_seconds'].toString());
      if (secs != null) {
        parsedUpdated =
            DateTime.fromMillisecondsSinceEpoch(secs * 1000, isUtc: true)
                .toIso8601String();
      }
    }

    return AttendanceSheetModel(
      id: json['id']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      className: json['className']?.toString() ?? '',
      section: json['section']?.toString() ?? '',
      records: ((json['records'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => AttendanceEntry.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      markedByUid: json['markedByUid']?.toString() ??
          json['updatedBy']?.toString() ??
          '',
      markedByName: json['markedByName']?.toString() ?? '',
      markedByRole: json['markedByRole']?.toString() ?? '',
      updatedAt: parsedUpdated,
    );
  }

  static String _csvCell(String raw) {
    final safe = RegExp(r'^[=+\-@\t\r]').hasMatch(raw) ? "'$raw" : raw;
    return '"${safe.replaceAll('"', '""')}"';
  }

  static Uint8List buildCsvBytes(List<AttendanceSheetModel> sheets) {
    final lines = <String>[
      [
        'Date',
        'Class',
        'Section',
        'Admission No',
        'Student Name',
        'Status',
        'Marked By',
        'Marked Role',
        'Updated At',
      ].map(_csvCell).join(','),
    ];

    for (final s in sheets) {
      final role = s.markedByRole == 'teacher' ? 'Teacher' : 'School Admin';
      for (final r in s.records) {
        lines.add(
          [
            s.date,
            s.className,
            s.section,
            r.admissionNo,
            r.studentName,
            r.status,
            s.markedByName.isNotEmpty ? s.markedByName : role,
            role,
            s.formattedUpdatedAt,
          ].map(_csvCell).join(','),
        );
      }
    }

    return Uint8List.fromList(utf8.encode('\uFEFF${lines.join('\r\n')}'));
  }
}

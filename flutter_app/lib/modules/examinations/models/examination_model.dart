class ExamResultEntry {
  final String studentName;
  final String admissionNo;
  final double marksObtained;
  final String grade;
  final String remarks;

  const ExamResultEntry({
    required this.studentName,
    required this.admissionNo,
    required this.marksObtained,
    this.grade = '',
    this.remarks = '',
  });

  factory ExamResultEntry.fromJson(Map<String, dynamic> json) {
    return ExamResultEntry(
      studentName: json['studentName']?.toString() ?? '',
      admissionNo: json['admissionNo']?.toString() ?? '',
      marksObtained: (json['marksObtained'] as num?)?.toDouble() ?? 0,
      grade: json['grade']?.toString() ?? '',
      remarks: json['remarks']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toPayload() => {
        'studentName': studentName,
        'admissionNo': admissionNo,
        'marksObtained': marksObtained,
        'grade': grade,
        'remarks': remarks,
      };
}

class ExaminationModel {
  final String id;
  final String examName;
  final String className;
  final String subject;
  final String examDate;
  final int maxMarks;
  final int passingMarks;
  final List<ExamResultEntry> results;

  const ExaminationModel({
    required this.id,
    required this.examName,
    required this.className,
    required this.subject,
    required this.examDate,
    this.maxMarks = 100,
    this.passingMarks = 33,
    this.results = const [],
  });

  factory ExaminationModel.fromJson(Map<String, dynamic> json) {
    return ExaminationModel(
      id: json['id']?.toString() ?? '',
      examName: json['examName']?.toString() ?? '',
      className: json['className']?.toString() ?? '',
      subject: json['subject']?.toString() ?? '',
      examDate: json['examDate']?.toString() ?? '',
      maxMarks: (json['maxMarks'] as num?)?.toInt() ?? 100,
      passingMarks: (json['passingMarks'] as num?)?.toInt() ?? 33,
      results: ((json['results'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => ExamResultEntry.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

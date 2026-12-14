class SchoolClassModel {
  final String id;
  final String className;
  final String section;
  final String classTeacherName;
  final List<String> subjects;
  final String roomNo;
  final int capacity;

  const SchoolClassModel({
    required this.id,
    required this.className,
    required this.section,
    this.classTeacherName = '',
    this.subjects = const [],
    this.roomNo = '',
    this.capacity = 40,
  });

  factory SchoolClassModel.fromJson(Map<String, dynamic> json) {
    return SchoolClassModel(
      id: json['id']?.toString() ?? '',
      className: json['className']?.toString() ?? '',
      section: json['section']?.toString() ?? '',
      classTeacherName: json['classTeacherName']?.toString() ?? '',
      subjects: ((json['subjects'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      roomNo: json['roomNo']?.toString() ?? '',
      capacity: (json['capacity'] as num?)?.toInt() ?? 40,
    );
  }

  Map<String, dynamic> toPayload() => {
        'className': className,
        'section': section,
        'classTeacherName': classTeacherName,
        'subjects': subjects,
        'roomNo': roomNo,
        'capacity': capacity,
      };
}

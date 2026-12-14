class TimetableSlotModel {
  final String id;
  final String className;
  final String section;
  final String dayOfWeek;
  final int periodNumber;
  final String startTime;
  final String endTime;
  final String subject;
  final String teacherName;
  final String roomNo;

  const TimetableSlotModel({
    required this.id,
    required this.className,
    required this.section,
    required this.dayOfWeek,
    required this.periodNumber,
    required this.startTime,
    required this.endTime,
    required this.subject,
    required this.teacherName,
    this.roomNo = '',
  });

  factory TimetableSlotModel.fromJson(Map<String, dynamic> json) {
    return TimetableSlotModel(
      id: json['id']?.toString() ?? '',
      className: json['className']?.toString() ?? '',
      section: json['section']?.toString() ?? '',
      dayOfWeek: json['dayOfWeek']?.toString() ?? 'Monday',
      periodNumber: (json['periodNumber'] as num?)?.toInt() ?? 1,
      startTime: json['startTime']?.toString() ?? '',
      endTime: json['endTime']?.toString() ?? '',
      subject: json['subject']?.toString() ?? '',
      teacherName: json['teacherName']?.toString() ?? '',
      roomNo: json['roomNo']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toPayload() => {
        'className': className,
        'section': section,
        'dayOfWeek': dayOfWeek,
        'periodNumber': periodNumber,
        'startTime': startTime,
        'endTime': endTime,
        'subject': subject,
        'teacherName': teacherName,
        'roomNo': roomNo,
      };
}

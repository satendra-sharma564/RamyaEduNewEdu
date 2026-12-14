class SchoolSettingsModel {
  final String schoolName;
  final String schoolCode;
  final String principalName;
  final String phone;
  final String address;
  final String website;
  final String academicYear;
  final String schoolTiming;
  final String attendanceMode;
  final String currencySymbol;
  final String receiptPrefix;

  const SchoolSettingsModel({
    this.schoolName = '',
    this.schoolCode = '',
    this.principalName = '',
    this.phone = '',
    this.address = '',
    this.website = '',
    this.academicYear = '2026-2027',
    this.schoolTiming = '08:00 AM - 02:00 PM',
    this.attendanceMode = 'Daily',
    this.currencySymbol = '₹',
    this.receiptPrefix = 'RCPT-',
  });

  factory SchoolSettingsModel.fromJson(Map<String, dynamic> json) {
    return SchoolSettingsModel(
      schoolName: json['schoolName']?.toString() ?? '',
      schoolCode: json['schoolCode']?.toString() ?? '',
      principalName: json['principalName']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      website: json['website']?.toString() ?? '',
      academicYear: json['academicYear']?.toString() ?? '2026-2027',
      schoolTiming: json['schoolTiming']?.toString() ?? '08:00 AM - 02:00 PM',
      attendanceMode: json['attendanceMode']?.toString() ?? 'Daily',
      currencySymbol: json['currencySymbol']?.toString() ?? '₹',
      receiptPrefix: json['receiptPrefix']?.toString() ?? 'RCPT-',
    );
  }
}

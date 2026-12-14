class LicenseItemModel {
  final String id;
  final String schoolId;
  final String schoolName;
  final String planName;
  final String licenseKey;
  final String expiryDate;
  final int maxHosts;
  final String status;
  final String notes;

  const LicenseItemModel({
    required this.id,
    required this.schoolId,
    required this.schoolName,
    required this.planName,
    required this.licenseKey,
    required this.expiryDate,
    required this.maxHosts,
    required this.status,
    this.notes = '',
  });

  factory LicenseItemModel.fromJson(Map<String, dynamic> json) {
    return LicenseItemModel(
      id: (json['id'] ?? '').toString(),
      schoolId: (json['schoolId'] ?? '').toString(),
      schoolName: (json['schoolName'] ?? '').toString(),
      planName: (json['planName'] ?? '').toString(),
      licenseKey: (json['licenseKey'] ?? '').toString(),
      expiryDate: (json['expiryDate'] ?? '').toString(),
      maxHosts: (json['maxHosts'] as num?)?.toInt() ?? 1,
      status: (json['status'] ?? 'Active').toString(),
      notes: (json['notes'] ?? '').toString(),
    );
  }
}

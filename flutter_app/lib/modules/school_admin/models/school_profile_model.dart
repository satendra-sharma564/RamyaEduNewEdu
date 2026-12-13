class SchoolProfileModel {
  final String id;
  final String schoolName;
  final String schoolCode;
  final String email;
  final String phone;
  final String address;
  final String principalName;
  final String website;
  final String adminName;
  final String adminEmail;
  final String adminPhone;
  final String status;

  const SchoolProfileModel({
    required this.id,
    required this.schoolName,
    required this.schoolCode,
    required this.email,
    required this.phone,
    required this.address,
    required this.principalName,
    required this.website,
    required this.adminName,
    required this.adminEmail,
    required this.adminPhone,
    required this.status,
  });

  factory SchoolProfileModel.fromJson(Map<String, dynamic> json) {
    return SchoolProfileModel(
      id: json['id']?.toString() ?? '',
      schoolName: json['name']?.toString() ?? '',
      schoolCode: json['schoolCode']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      principalName: json['principalName']?.toString() ?? '',
      website: json['website']?.toString() ?? '',
      adminName: json['adminName']?.toString() ?? '',
      adminEmail: json['adminEmail']?.toString() ?? '',
      adminPhone: json['adminPhone']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
    );
  }
}

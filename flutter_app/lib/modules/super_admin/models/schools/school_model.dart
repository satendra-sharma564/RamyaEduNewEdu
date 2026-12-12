
class SchoolModel {
  final String id;
  final String schoolName;
  final String schoolCode;
  final String email;
  final String phone;
  final String address;
  final String city;
  final String state;
  final String principalName;
  final String website;
  final String adminUid;
  final String adminName;
  final String adminEmail;
  final String adminPhone;
  final String status;
  final DateTime createdAt;

  const SchoolModel({
    required this.id,
    required this.schoolName,
    required this.schoolCode,
    required this.email,
    required this.phone,
    required this.address,
    this.city = '',
    this.state = '',
    this.principalName = '',
    this.website = '',
    this.adminUid = '',
    this.adminName = '',
    this.adminEmail = '',
    this.adminPhone = '',
    required this.status,
    required this.createdAt,
  });

  static DateTime _parseDate(dynamic value) {
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }

    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    }

    if (value is Map) {
      final seconds = value['_seconds'] ?? value['seconds'];

      if (seconds is num) {
        return DateTime.fromMillisecondsSinceEpoch(
          seconds.toInt() * 1000,
        );
      }
    }

    return DateTime.now();
  }

  factory SchoolModel.fromJson(Map<String, dynamic> json) {
    return SchoolModel(
      id: json['id']?.toString() ?? '',
      schoolName: (json['name'] ?? json['schoolName'] ?? '').toString(),
      schoolCode: json['schoolCode']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      principalName: json['principalName']?.toString() ?? '',
      website: json['website']?.toString() ?? '',
      adminUid: json['adminUid']?.toString() ?? '',
      adminName: json['adminName']?.toString() ?? '',
      adminEmail: json['adminEmail']?.toString() ?? '',
      adminPhone: json['adminPhone']?.toString() ?? '',
      status: json['status']?.toString() ?? 'active',
      createdAt: _parseDate(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': schoolName,
      'schoolCode': schoolCode,
      'email': email,
      'phone': phone,
      'address': address,
      'city': city,
      'state': state,
      'principalName': principalName,
      'website': website,
      'adminUid': adminUid,
      'adminName': adminName,
      'adminEmail': adminEmail,
      'adminPhone': adminPhone,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class StaffMemberModel {
  final String id;
  final String employeeId;
  final String name;
  final String roleCategory;
  final String subjectOrDepartment;
  final String qualification;
  final String phone;
  final String email;
  final String status;
  final bool hasLogin;
  final String authUid;

  const StaffMemberModel({
    required this.id,
    required this.employeeId,
    required this.name,
    required this.roleCategory,
    required this.subjectOrDepartment,
    this.qualification = '',
    required this.phone,
    this.email = '',
    this.status = 'Active',
    this.hasLogin = false,
    this.authUid = '',
  });

  factory StaffMemberModel.fromJson(Map<String, dynamic> json) {
    return StaffMemberModel(
      id: json['id']?.toString() ?? '',
      employeeId: json['employeeId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      roleCategory: json['roleCategory']?.toString() ?? 'Teacher',
      subjectOrDepartment: json['subjectOrDepartment']?.toString() ?? '',
      qualification: json['qualification']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Active',
      hasLogin: json['hasLogin'] == true ||
          (json['authUid']?.toString().isNotEmpty ?? false),
      authUid: json['authUid']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toPayload({
    bool createLogin = false,
    String password = '',
  }) =>
      {
        'employeeId': employeeId,
        'name': name,
        'roleCategory': roleCategory,
        'subjectOrDepartment': subjectOrDepartment,
        'qualification': qualification,
        'phone': phone,
        'email': email,
        'status': status,
        if (createLogin) 'createLogin': true,
        if (createLogin && password.isNotEmpty) 'password': password,
      };
}

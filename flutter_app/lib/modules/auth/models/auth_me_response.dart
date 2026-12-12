class AuthMeResponse {
  final bool success;
  final String message;
  final AuthUserModel user;

  const AuthMeResponse({
    required this.success,
    required this.message,
    required this.user,
  });

  factory AuthMeResponse.fromJson(Map<String, dynamic> json) {
    return AuthMeResponse(
      success: json['success'] == true,
      message: json['message'] as String? ?? '',
      user: AuthUserModel.fromJson(
        Map<String, dynamic>.from(json['user'] as Map),
      ),
    );
  }
}

class AuthUserModel {
  final String uid;
  final String? email;
  final bool emailVerified;
  final String? role;

  const AuthUserModel({
    required this.uid,
    this.email,
    required this.emailVerified,
    this.role,
  });

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    return AuthUserModel(
      uid: json['uid'] as String,
      email: json['email'] as String?,
      emailVerified: json['emailVerified'] == true,
      role: json['role'] as String?,
    );
  }
}

class SubscriptionAccessInfo {
  final String accessMode;
  final String reasonCode;
  final String message;
  final String expiryDate;
  final String readOnlyEndsOn;
  final int graceDaysTotal;
  final int graceDaysRemaining;

  const SubscriptionAccessInfo({
    this.accessMode = 'active',
    this.reasonCode = 'ACTIVE',
    this.message = '',
    this.expiryDate = '',
    this.readOnlyEndsOn = '',
    this.graceDaysTotal = 15,
    this.graceDaysRemaining = 15,
  });

  bool get isReadOnly => accessMode == 'read_only';
  bool get isBlocked => accessMode == 'blocked';

  factory SubscriptionAccessInfo.fromJson(Map<String, dynamic> json) {
    return SubscriptionAccessInfo(
      accessMode: (json['accessMode'] ?? 'active').toString(),
      reasonCode: (json['reasonCode'] ?? 'ACTIVE').toString(),
      message: (json['message'] ?? '').toString(),
      expiryDate: (json['expiryDate'] ?? '').toString(),
      readOnlyEndsOn: (json['readOnlyEndsOn'] ?? '').toString(),
      graceDaysTotal: (json['graceDaysTotal'] as num?)?.toInt() ?? 15,
      graceDaysRemaining: (json['graceDaysRemaining'] as num?)?.toInt() ?? 0,
    );
  }
}

class AuthMeResponse {
  final bool success;
  final String message;
  final AuthUserModel user;
  final SubscriptionAccessInfo? subscriptionAccess;

  const AuthMeResponse({
    required this.success,
    required this.message,
    required this.user,
    this.subscriptionAccess,
  });

  factory AuthMeResponse.fromJson(Map<String, dynamic> json) {
    final accessRaw = json['subscriptionAccess'];
    return AuthMeResponse(
      success: json['success'] == true,
      message: json['message'] as String? ?? '',
      user: AuthUserModel.fromJson(
        Map<String, dynamic>.from(json['user'] as Map),
      ),
      subscriptionAccess: accessRaw is Map
          ? SubscriptionAccessInfo.fromJson(
              Map<String, dynamic>.from(accessRaw),
            )
          : null,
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

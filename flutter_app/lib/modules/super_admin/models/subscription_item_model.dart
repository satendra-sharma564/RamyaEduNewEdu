class SubscriptionItemModel {
  final String id;
  final String schoolId;
  final String schoolName;
  final String planName;
  final double amount;
  final String currency;
  final String billingCycle;
  final String startDate;
  final String expiryDate;
  final String status;
  final bool autoRenew;
  final int? gracePeriodDays;
  final int effectiveGraceDays;
  final String accessMode;
  final String readOnlyEndsOn;
  final int graceDaysRemaining;
  final String notes;
  final String renewedAt;

  const SubscriptionItemModel({
    required this.id,
    required this.schoolId,
    required this.schoolName,
    required this.planName,
    required this.amount,
    required this.currency,
    required this.billingCycle,
    required this.startDate,
    required this.expiryDate,
    required this.status,
    this.autoRenew = false,
    this.gracePeriodDays,
    this.effectiveGraceDays = 15,
    this.accessMode = 'active',
    this.readOnlyEndsOn = '',
    this.graceDaysRemaining = 15,
    this.notes = '',
    this.renewedAt = '',
  });

  int? get daysRemaining {
    final parsed = DateTime.tryParse(expiryDate);
    if (parsed == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final exp = DateTime(parsed.year, parsed.month, parsed.day);
    return exp.difference(today).inDays;
  }

  bool get isPastExpiry {
    final d = daysRemaining;
    return d != null && d < 0;
  }

  bool get isExpiringSoon {
    final d = daysRemaining;
    return (status == 'Active' || status == 'Trial') &&
        d != null &&
        d >= 0 &&
        d <= 30;
  }

  factory SubscriptionItemModel.fromJson(Map<String, dynamic> json) {
    final customGraceRaw = json['gracePeriodDays'];
    final customGrace =
        customGraceRaw is num ? customGraceRaw.toInt() : null;
    return SubscriptionItemModel(
      id: (json['id'] ?? '').toString(),
      schoolId: (json['schoolId'] ?? '').toString(),
      schoolName: (json['schoolName'] ?? '').toString(),
      planName: (json['planName'] ?? '').toString(),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: (json['currency'] ?? 'INR').toString(),
      billingCycle: (json['billingCycle'] ?? 'Annual').toString(),
      startDate: (json['startDate'] ?? '').toString(),
      expiryDate: (json['expiryDate'] ?? '').toString(),
      status: (json['status'] ?? 'Active').toString(),
      autoRenew: json['autoRenew'] == true,
      gracePeriodDays: customGrace,
      effectiveGraceDays:
          (json['effectiveGraceDays'] as num?)?.toInt() ?? customGrace ?? 15,
      accessMode: (json['accessMode'] ?? 'active').toString(),
      readOnlyEndsOn: (json['readOnlyEndsOn'] ?? '').toString(),
      graceDaysRemaining:
          (json['graceDaysRemaining'] as num?)?.toInt() ?? 0,
      notes: (json['notes'] ?? '').toString(),
      renewedAt: (json['renewedAt'] ?? '').toString(),
    );
  }
}

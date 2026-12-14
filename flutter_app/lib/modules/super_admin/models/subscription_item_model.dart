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
  final String notes;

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
    this.notes = '',
  });

  factory SubscriptionItemModel.fromJson(Map<String, dynamic> json) {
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
      notes: (json['notes'] ?? '').toString(),
    );
  }
}

class PaymentRecordModel {
  final String id;
  final String schoolId;
  final String schoolName;
  final String subscriptionId;
  final String planName;
  final double amount;
  final String currency;
  final String paymentMethod;
  final String referenceNo;
  final String status;
  final String notes;
  final String createdAt;

  const PaymentRecordModel({
    required this.id,
    required this.schoolId,
    required this.schoolName,
    required this.subscriptionId,
    required this.planName,
    required this.amount,
    required this.currency,
    required this.paymentMethod,
    required this.referenceNo,
    required this.status,
    this.notes = '',
    this.createdAt = '',
  });

  factory PaymentRecordModel.fromJson(Map<String, dynamic> json) {
    return PaymentRecordModel(
      id: (json['id'] ?? '').toString(),
      schoolId: (json['schoolId'] ?? '').toString(),
      schoolName: (json['schoolName'] ?? '').toString(),
      subscriptionId: (json['subscriptionId'] ?? '').toString(),
      planName: (json['planName'] ?? '').toString(),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: (json['currency'] ?? 'INR').toString(),
      paymentMethod: (json['paymentMethod'] ?? 'Razorpay').toString(),
      referenceNo: (json['referenceNo'] ?? '').toString(),
      status: (json['status'] ?? 'Pending').toString(),
      notes: (json['notes'] ?? '').toString(),
      createdAt: (json['createdAt'] ?? '').toString(),
    );
  }
}

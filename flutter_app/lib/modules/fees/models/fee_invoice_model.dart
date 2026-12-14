class FeeInvoiceModel {
  final String id;
  final String studentName;
  final String admissionNo;
  final String feeTitle;
  final double amount;
  final double paidAmount;
  final String dueDate;
  final String status;
  final String paymentMethod;
  final String receiptNo;

  const FeeInvoiceModel({
    required this.id,
    required this.studentName,
    required this.admissionNo,
    required this.feeTitle,
    required this.amount,
    this.paidAmount = 0,
    required this.dueDate,
    this.status = 'Pending',
    this.paymentMethod = 'Cash',
    this.receiptNo = '',
  });

  double get balance => (amount - paidAmount).clamp(0, amount);

  factory FeeInvoiceModel.fromJson(Map<String, dynamic> json) {
    return FeeInvoiceModel(
      id: json['id']?.toString() ?? '',
      studentName: json['studentName']?.toString() ?? '',
      admissionNo: json['admissionNo']?.toString() ?? '',
      feeTitle: json['feeTitle']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0,
      dueDate: json['dueDate']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Pending',
      paymentMethod: json['paymentMethod']?.toString() ?? 'Cash',
      receiptNo: json['receiptNo']?.toString() ?? '',
    );
  }
}

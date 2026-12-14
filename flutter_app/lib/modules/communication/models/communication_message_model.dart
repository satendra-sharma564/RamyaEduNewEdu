class CommunicationMessageModel {
  final String id;
  final String recipientGroup;
  final String channel;
  final String targetClass;
  final String subject;
  final String message;
  final String sentAt;

  const CommunicationMessageModel({
    required this.id,
    required this.recipientGroup,
    required this.channel,
    required this.targetClass,
    required this.subject,
    required this.message,
    required this.sentAt,
  });

  factory CommunicationMessageModel.fromJson(Map<String, dynamic> json) {
    return CommunicationMessageModel(
      id: (json['id'] ?? '').toString(),
      recipientGroup: (json['recipientGroup'] ?? 'All Parents').toString(),
      channel: (json['channel'] ?? 'In-App').toString(),
      targetClass: (json['targetClass'] ?? '').toString(),
      subject: (json['subject'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      sentAt: (json['sentAt'] ?? '').toString(),
    );
  }
}

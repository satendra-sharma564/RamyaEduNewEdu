class SupportTicketModel {
  final String id;
  final String schoolId;
  final String schoolName;
  final String subject;
  final String description;
  final String category;
  final String priority;
  final String status;
  final String resolutionNote;
  final String createdAt;

  const SupportTicketModel({
    required this.id,
    required this.schoolId,
    required this.schoolName,
    required this.subject,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    this.resolutionNote = '',
    this.createdAt = '',
  });

  factory SupportTicketModel.fromJson(Map<String, dynamic> json) {
    return SupportTicketModel(
      id: (json['id'] ?? '').toString(),
      schoolId: (json['schoolId'] ?? '').toString(),
      schoolName: (json['schoolName'] ?? '').toString(),
      subject: (json['subject'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      category: (json['category'] ?? 'Technical').toString(),
      priority: (json['priority'] ?? 'Medium').toString(),
      status: (json['status'] ?? 'Open').toString(),
      resolutionNote: (json['resolutionNote'] ?? '').toString(),
      createdAt: (json['createdAt'] ?? '').toString(),
    );
  }
}

class NoticeItemModel {
  final String id;
  final String title;
  final String description;
  final String audience;
  final String priority;
  final String createdAt;

  const NoticeItemModel({
    required this.id,
    required this.title,
    required this.description,
    required this.audience,
    required this.priority,
    required this.createdAt,
  });

  factory NoticeItemModel.fromJson(Map<String, dynamic> json) {
    return NoticeItemModel(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      audience: (json['audience'] ?? 'All').toString(),
      priority: (json['priority'] ?? 'Normal').toString(),
      createdAt: (json['createdAt'] ?? '').toString(),
    );
  }
}

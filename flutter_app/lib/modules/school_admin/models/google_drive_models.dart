class GoogleDriveStatusModel {
  final bool connected;
  final String? accountEmail;
  final DateTime? connectedAt;

  const GoogleDriveStatusModel({
    required this.connected,
    this.accountEmail,
    this.connectedAt,
  });

  factory GoogleDriveStatusModel.fromJson(Map<String, dynamic> json) {
    final rawDate = json['connectedAt']?.toString();
    return GoogleDriveStatusModel(
      connected: json['connected'] == true,
      accountEmail: json['accountEmail']?.toString(),
      connectedAt: rawDate != null && rawDate.isNotEmpty
          ? DateTime.tryParse(rawDate)
          : null,
    );
  }
}

class SchoolDocumentItem {
  final String fileId;
  final String name;
  final String mimeType;
  final String sizeBytes;
  final DateTime? uploadedAt;

  const SchoolDocumentItem({
    required this.fileId,
    required this.name,
    required this.mimeType,
    required this.sizeBytes,
    this.uploadedAt,
  });

  factory SchoolDocumentItem.fromJson(Map<String, dynamic> json) {
    final rawDate = json['uploadedAt']?.toString();
    return SchoolDocumentItem(
      fileId: json['fileId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      mimeType: json['mimeType']?.toString() ?? 'application/octet-stream',
      sizeBytes: json['size']?.toString() ?? '0',
      uploadedAt: rawDate != null && rawDate.isNotEmpty
          ? DateTime.tryParse(rawDate)
          : null,
    );
  }
}

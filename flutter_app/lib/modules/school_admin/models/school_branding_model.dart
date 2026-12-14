class SchoolBrandingAsset {
  final String type;
  final String fileId;
  final String name;
  final String mimeType;
  final DateTime? uploadedAt;

  const SchoolBrandingAsset({
    required this.type,
    required this.fileId,
    required this.name,
    required this.mimeType,
    this.uploadedAt,
  });

  factory SchoolBrandingAsset.fromJson(Map<String, dynamic> json) {
    DateTime? date;

    final rawDate = json['uploadedAt'];
    if (rawDate is String && rawDate.isNotEmpty) {
      date = DateTime.tryParse(rawDate);
    }

    return SchoolBrandingAsset(
      type: json['type']?.toString() ?? '',
      fileId: json['fileId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      mimeType: json['mimeType']?.toString() ?? '',
      uploadedAt: date,
    );
  }
}

class SchoolBrandingModel {
  final SchoolBrandingAsset? logo;
  final SchoolBrandingAsset? banner;

  const SchoolBrandingModel({
    this.logo,
    this.banner,
  });

  factory SchoolBrandingModel.fromJson(Map<String, dynamic> json) {
    final logoJson = json['logo'];
    final bannerJson = json['banner'];

    return SchoolBrandingModel(
      logo: logoJson is Map
          ? SchoolBrandingAsset.fromJson(
              Map<String, dynamic>.from(logoJson),
            )
          : null,
      banner: bannerJson is Map
          ? SchoolBrandingAsset.fromJson(
              Map<String, dynamic>.from(bannerJson),
            )
          : null,
    );
  }
}

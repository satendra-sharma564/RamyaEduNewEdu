class PlatformSettingsModel {
  final String platformName;
  final String supportEmail;
  final String supportPhone;
  final String defaultCurrency;
  final int defaultTrialDays;
  final int defaultGraceDays;
  final bool maintenanceMode;
  final bool allowNewRegistrations;

  const PlatformSettingsModel({
    this.platformName = 'RamyaEdu',
    this.supportEmail = 'support@ramyaedu.com',
    this.supportPhone = '+91-9000000000',
    this.defaultCurrency = 'INR',
    this.defaultTrialDays = 14,
    this.defaultGraceDays = 14,
    this.maintenanceMode = false,
    this.allowNewRegistrations = true,
  });

  factory PlatformSettingsModel.fromJson(Map<String, dynamic> json) {
    return PlatformSettingsModel(
      platformName: (json['platformName'] ?? 'RamyaEdu').toString(),
      supportEmail: (json['supportEmail'] ?? 'support@ramyaedu.com').toString(),
      supportPhone: (json['supportPhone'] ?? '+91-9000000000').toString(),
      defaultCurrency: (json['defaultCurrency'] ?? 'INR').toString(),
      defaultTrialDays: (json['defaultTrialDays'] as num?)?.toInt() ?? 14,
      defaultGraceDays: (json['defaultGraceDays'] as num?)?.toInt() ?? 14,
      maintenanceMode: json['maintenanceMode'] == true,
      allowNewRegistrations: json['allowNewRegistrations'] != false,
    );
  }
}

class PlatformAnalyticsModel {
  final int totalSchools;
  final int activeSchools;
  final int inactiveSchools;
  final Map<String, int> subscriptionBreakdown;
  final Map<String, int> planBreakdown;
  final Map<String, int> licenseBreakdown;
  final double paidRevenue;
  final double pendingRevenue;
  final double refundedRevenue;
  final int paidCount;
  final int pendingCount;
  final int failedCount;
  final Map<String, int> ticketBreakdown;

  const PlatformAnalyticsModel({
    this.totalSchools = 0,
    this.activeSchools = 0,
    this.inactiveSchools = 0,
    this.subscriptionBreakdown = const {},
    this.planBreakdown = const {},
    this.licenseBreakdown = const {},
    this.paidRevenue = 0,
    this.pendingRevenue = 0,
    this.refundedRevenue = 0,
    this.paidCount = 0,
    this.pendingCount = 0,
    this.failedCount = 0,
    this.ticketBreakdown = const {},
  });

  static Map<String, int> _intMap(dynamic raw) {
    if (raw is! Map) return const {};
    return raw.map((k, v) => MapEntry(k.toString(), (v as num?)?.toInt() ?? 0));
  }

  factory PlatformAnalyticsModel.fromJson(Map<String, dynamic> json) {
    final schoolStatus = (json['schoolStatus'] as Map?) ?? const {};
    final rev = (json['revenueSummary'] as Map?) ?? const {};
    return PlatformAnalyticsModel(
      totalSchools: (json['totalSchools'] as num?)?.toInt() ?? 0,
      activeSchools: (schoolStatus['active'] as num?)?.toInt() ?? 0,
      inactiveSchools: (schoolStatus['inactive'] as num?)?.toInt() ?? 0,
      subscriptionBreakdown: _intMap(json['subscriptionBreakdown']),
      planBreakdown: _intMap(json['planBreakdown']),
      licenseBreakdown: _intMap(json['licenseBreakdown']),
      paidRevenue: (rev['paidAmount'] as num?)?.toDouble() ?? 0.0,
      pendingRevenue: (rev['pendingAmount'] as num?)?.toDouble() ?? 0.0,
      refundedRevenue: (rev['refundedAmount'] as num?)?.toDouble() ?? 0.0,
      paidCount: (rev['paidCount'] as num?)?.toInt() ?? 0,
      pendingCount: (rev['pendingCount'] as num?)?.toInt() ?? 0,
      failedCount: (rev['failedCount'] as num?)?.toInt() ?? 0,
      ticketBreakdown: _intMap(json['ticketBreakdown']),
    );
  }
}

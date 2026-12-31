import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/modules/super_admin/controllers/analytics_controller.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import 'package:ramyaedu_app/shared/widgets/premium_ui_widgets.dart';

class ReportsAnalyticsPage extends StatelessWidget {
  const ReportsAnalyticsPage({super.key});

  Widget _kvRow(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: AppTheme.surfaceMuted,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<AnalyticsController>()
        ? Get.find<AnalyticsController>()
        : Get.put(AnalyticsController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'Reports & Analytics',
            subtitle:
                'Live breakdown of school adoption, subscriptions, licensing & billing health.',
            icon: Icons.analytics_rounded,
            onRefresh: controller.fetchAnalytics,
          ),
          const SizedBox(height: 18),
          Obx(() {
            if (controller.errorMessage.value.isNotEmpty) {
              return ErpErrorBanner(
                message: controller.errorMessage.value,
                onRetry: controller.fetchAnalytics,
              );
            }
            if (controller.isLoading.value &&
                controller.analytics.value.totalSchools == 0) {
              return Container(
                decoration: AppTheme.elevatedCardDecoration,
                padding: const EdgeInsets.all(40),
                child: const Center(child: CircularProgressIndicator()),
              );
            }

            final a = controller.analytics.value;
            return LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth >= 820
                    ? (constraints.maxWidth - 16) / 2
                    : constraints.maxWidth;

                return Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    SizedBox(
                      width: width,
                      child: PremiumSectionCard(
                        title: 'Schools Overview',
                        subtitle: 'Active vs inactive platform schools',
                        icon: Icons.apartment_rounded,
                        accentColor: AppTheme.indigo,
                        child: Column(
                          children: [
                            if (a.totalSchools > 0) ...[
                              SizedBox(
                                height: 140,
                                child: PieChart(
                                  PieChartData(
                                    centerSpaceRadius: 34,
                                    sectionsSpace: 3,
                                    sections: [
                                      PieChartSectionData(
                                        value: a.activeSchools.toDouble(),
                                        color: AppTheme.success,
                                        radius: 22,
                                        title: '${a.activeSchools}',
                                        titleStyle: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      PieChartSectionData(
                                        value: a.inactiveSchools.toDouble(),
                                        color: AppTheme.warning,
                                        radius: 20,
                                        title: '${a.inactiveSchools}',
                                        titleStyle: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],
                            _kvRow('Total Registered', a.totalSchools.toString()),
                            _kvRow('Active Schools', a.activeSchools.toString()),
                            _kvRow(
                              'Suspended / Inactive',
                              a.inactiveSchools.toString(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: PremiumSectionCard(
                        title: 'Revenue Summary',
                        subtitle: 'Verified collections vs pending dues',
                        icon: Icons.currency_rupee_rounded,
                        accentColor: AppTheme.success,
                        child: Column(
                          children: [
                            if (a.paidRevenue + a.pendingRevenue > 0) ...[
                              SizedBox(
                                height: 140,
                                child: PieChart(
                                  PieChartData(
                                    centerSpaceRadius: 34,
                                    sectionsSpace: 3,
                                    sections: [
                                      PieChartSectionData(
                                        value: a.paidRevenue,
                                        color: AppTheme.success,
                                        radius: 22,
                                        showTitle: false,
                                      ),
                                      PieChartSectionData(
                                        value: a.pendingRevenue,
                                        color: AppTheme.warning,
                                        radius: 20,
                                        showTitle: false,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                            ],
                            _kvRow(
                              'Paid Revenue (${a.paidCount} tx)',
                              '₹${a.paidRevenue.toStringAsFixed(0)}',
                            ),
                            _kvRow(
                              'Pending Balance (${a.pendingCount} tx)',
                              '₹${a.pendingRevenue.toStringAsFixed(0)}',
                            ),
                            _kvRow(
                              'Refunded / Failed (${a.failedCount} failed)',
                              '₹${a.refundedRevenue.toStringAsFixed(0)}',
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: PremiumSectionCard(
                        title: 'Subscriptions Breakdown',
                        subtitle: 'Active vs pending & expiring plans',
                        icon: Icons.subscriptions_rounded,
                        accentColor: AppTheme.violet,
                        child: a.subscriptionBreakdown.isEmpty
                            ? const Text(
                                'No subscriptions recorded yet.',
                                style: TextStyle(color: AppTheme.textSecondary),
                              )
                            : Column(
                                children: a.subscriptionBreakdown.entries
                                    .map((e) => _kvRow(e.key, e.value.toString()))
                                    .toList(),
                              ),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: PremiumSectionCard(
                        title: 'Licenses & Support SLA',
                        subtitle: 'Host activations & support queue status',
                        icon: Icons.verified_user_rounded,
                        accentColor: AppTheme.sky,
                        child: (a.licenseBreakdown.isEmpty &&
                                a.ticketBreakdown.isEmpty)
                            ? const Text(
                                'No licenses or support tickets recorded yet.',
                                style: TextStyle(color: AppTheme.textSecondary),
                              )
                            : Column(
                                children: [
                                  ...a.licenseBreakdown.entries.map(
                                    (e) => _kvRow(
                                      'License: ${e.key}',
                                      '${e.value}',
                                    ),
                                  ),
                                  ...a.ticketBreakdown.entries.map(
                                    (e) => _kvRow(
                                      'Ticket: ${e.key}',
                                      '${e.value}',
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                );
              },
            );
          }),
        ],
      ),
    );
  }
}

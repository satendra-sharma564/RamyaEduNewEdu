import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/modules/super_admin/controllers/analytics_controller.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';

class ReportsAnalyticsPage extends StatelessWidget {
  const ReportsAnalyticsPage({super.key});

  Widget _metricCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> rows,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...rows,
          ],
        ),
      ),
    );
  }

  Widget _kvRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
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
            icon: Icons.analytics_outlined,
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
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                ),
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
                      child: _metricCard(
                        title: 'Schools Overview',
                        icon: Icons.apartment_outlined,
                        color: AppTheme.primary,
                        rows: [
                          _kvRow('Total Registered', a.totalSchools.toString()),
                          _kvRow('Active Schools', a.activeSchools.toString()),
                          _kvRow(
                            'Suspended / Inactive',
                            a.inactiveSchools.toString(),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: _metricCard(
                        title: 'Revenue Summary',
                        icon: Icons.currency_rupee,
                        color: Colors.green,
                        rows: [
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
                    SizedBox(
                      width: width,
                      child: _metricCard(
                        title: 'Subscriptions Breakdown',
                        icon: Icons.subscriptions_outlined,
                        color: Colors.indigo,
                        rows: a.subscriptionBreakdown.isEmpty
                            ? [
                                const Text(
                                  'No subscriptions recorded yet.',
                                  style:
                                      TextStyle(color: AppTheme.textSecondary),
                                ),
                              ]
                            : a.subscriptionBreakdown.entries
                                .map((e) => _kvRow(e.key, e.value.toString()))
                                .toList(),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: _metricCard(
                        title: 'Licenses & Support SLA',
                        icon: Icons.verified_user_outlined,
                        color: Colors.deepPurple,
                        rows: [
                          if (a.licenseBreakdown.isEmpty &&
                              a.ticketBreakdown.isEmpty)
                            const Text(
                              'No licenses or support tickets recorded yet.',
                              style: TextStyle(color: AppTheme.textSecondary),
                            )
                          else ...[
                            ...a.licenseBreakdown.entries.map(
                              (e) => _kvRow('License: ${e.key}', '${e.value}'),
                            ),
                            ...a.ticketBreakdown.entries.map(
                              (e) => _kvRow('Ticket: ${e.key}', '${e.value}'),
                            ),
                          ],
                        ],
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

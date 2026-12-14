import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/parent_portal_controllers.dart';

class ParentNoticesPage extends StatelessWidget {
  const ParentNoticesPage({super.key});

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'Urgent':
        return Colors.red;
      case 'Important':
        return Colors.orange;
      default:
        return AppTheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ParentPortalNoticesController>()
        ? Get.find<ParentPortalNoticesController>()
        : Get.put(ParentPortalNoticesController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'Notices & Updates',
            subtitle: 'School circulars and parent-targeted announcements.',
            icon: Icons.campaign_outlined,
            onRefresh: controller.fetchNotices,
          ),
          const SizedBox(height: 18),
          Obx(() {
            if (controller.errorMessage.value.isNotEmpty) {
              return ErpErrorBanner(
                message: controller.errorMessage.value,
                onRetry: controller.fetchNotices,
              );
            }
            if (controller.isLoading.value &&
                controller.notices.isEmpty &&
                controller.communications.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                ),
              );
            }
            if (controller.notices.isEmpty &&
                controller.communications.isEmpty) {
              return const ErpEmptyState(
                icon: Icons.campaign_outlined,
                title: 'No notices or broadcasts yet',
                subtitle: 'Circulars and messages for parents will appear here.',
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (controller.communications.isNotEmpty) ...[
                  const Text(
                    'Parent Broadcasts',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...controller.communications.map(
                    (c) => Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.subject,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              children: [
                                ErpStatusPill(
                                  label: c.recipientGroup,
                                  color: Colors.teal,
                                ),
                                ErpStatusPill(
                                  label: c.channel,
                                  color: Colors.indigo,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              c.message,
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                if (controller.notices.isNotEmpty) ...[
                  const Text(
                    'Notice Board',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...controller.notices.map(
                    (n) => Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              n.title,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              children: [
                                ErpStatusPill(
                                  label: n.priority,
                                  color: _priorityColor(n.priority),
                                ),
                                ErpStatusPill(
                                  label: n.audience,
                                  color: Colors.blueGrey,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              n.description,
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            );
          }),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/teacher_timetable_controller.dart';

class TeacherNoticesPage extends StatelessWidget {
  const TeacherNoticesPage({super.key});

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
    final controller = Get.isRegistered<TeacherNoticesController>()
        ? Get.find<TeacherNoticesController>()
        : Get.put(TeacherNoticesController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'Notice Board',
            subtitle:
                'School circulars and announcements shared with teachers.',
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
            if (controller.isLoading.value && controller.notices.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                ),
              );
            }
            if (controller.notices.isEmpty) {
              return const ErpEmptyState(
                icon: Icons.campaign_outlined,
                title: 'No circulars available',
                subtitle: 'Notices targeted to All or Teachers will appear here.',
              );
            }

            return Column(
              children: controller.notices.map((n) {
                final dateStr = n.createdAt.length >= 10
                    ? n.createdAt.substring(0, 10)
                    : n.createdAt;
                return Card(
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
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            ErpStatusPill(
                              label: n.priority,
                              color: _priorityColor(n.priority),
                            ),
                            ErpStatusPill(
                              label: n.audience,
                              color: Colors.teal,
                            ),
                            if (dateStr.isNotEmpty)
                              ErpStatusPill(
                                label: dateStr,
                                color: Colors.blueGrey,
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          n.description,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.45,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          }),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/staff_portal_controllers.dart';

class StaffNoticesPage extends StatelessWidget {
  const StaffNoticesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<StaffNoticesDirectoryController>()
        ? Get.find<StaffNoticesDirectoryController>()
        : Get.put(StaffNoticesDirectoryController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Obx(() {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ErpPageHeader(
              title: 'Notices & Staff Directory',
              subtitle:
                  'Read school announcements and view campus staff contact details.',
              icon: Icons.campaign_outlined,
              onRefresh: controller.fetchNoticesAndDirectory,
            ),
            const SizedBox(height: 16),
            if (controller.errorMessage.value.isNotEmpty)
              ErpErrorBanner(
                message: controller.errorMessage.value,
                onRetry: controller.fetchNoticesAndDirectory,
              ),
            if (controller.isLoading.value &&
                controller.notices.isEmpty &&
                controller.directory.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              const Text(
                'School Notices',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              if (controller.notices.isEmpty)
                const ErpEmptyState(
                  icon: Icons.campaign_outlined,
                  title: 'No notices posted',
                  subtitle: 'Notices for All or Staff will appear here.',
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.notices.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final n = controller.notices[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.primary.withOpacity(0.1),
                          child: const Icon(
                            Icons.campaign_outlined,
                            color: AppTheme.primary,
                          ),
                        ),
                        title: Text(
                          n.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(n.description),
                        trailing: ErpStatusPill(
                          label: n.priority,
                          color: n.priority == 'Urgent'
                              ? Colors.red
                              : n.priority == 'Important'
                                  ? Colors.orange
                                  : AppTheme.primary,
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 24),
              const Text(
                'Campus Staff Directory',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              if (controller.directory.isEmpty)
                const ErpEmptyState(
                  icon: Icons.groups_outlined,
                  title: 'No staff contacts found',
                  subtitle: 'Active campus staff members will appear here.',
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.directory.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final member = controller.directory[index];
                    final isActive = member.status == 'Active';
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.primary,
                          child: Text(
                            member.name.isNotEmpty
                                ? member.name[0].toUpperCase()
                                : 'S',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text(
                          '${member.name} (${member.employeeId})',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${member.roleCategory} • ${member.subjectOrDepartment}${member.phone.isNotEmpty ? ' • ${member.phone}' : ''}',
                        ),
                        trailing: ErpStatusPill(
                          label: member.status,
                          color: isActive ? Colors.green : Colors.grey,
                        ),
                      ),
                    );
                  },
                ),
            ],
          ],
        );
      }),
    );
  }
}

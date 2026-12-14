import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/notices_controller.dart';

class NoticesPage extends StatelessWidget {
  const NoticesPage({super.key});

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

  Future<void> _openCreateDialog(
    BuildContext context,
    NoticesController controller,
  ) async {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String audience = 'All';
    String priority = 'Normal';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Publish School Notice'),
          content: SizedBox(
            width: 460,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Notice Title *'),
                    validator: (v) =>
                        (v == null || v.trim().length < 2) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: audience,
                    decoration: const InputDecoration(labelText: 'Audience'),
                    items: const [
                      'All',
                      'Students',
                      'Parents',
                      'Teachers',
                      'Staff',
                    ]
                        .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => audience = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: priority,
                    decoration: const InputDecoration(labelText: 'Priority'),
                    items: const ['Normal', 'Important', 'Urgent']
                        .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => priority = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: descCtrl,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Notice Details *',
                      alignLabelWithHint: true,
                    ),
                    validator: (v) =>
                        (v == null || v.trim().length < 4) ? 'Required' : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final ok = await controller.publishNotice({
                  'title': titleCtrl.text.trim(),
                  'description': descCtrl.text.trim(),
                  'audience': audience,
                  'priority': priority,
                });
                if (ok && ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Publish Notice'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<NoticesController>()
        ? Get.find<NoticesController>()
        : Get.put(NoticesController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'Notice Board',
            subtitle:
                'Publish school circulars and priority notices for students, parents, and teachers.',
            icon: Icons.campaign_outlined,
            onRefresh: controller.fetchNotices,
            actionLabel: 'Publish Notice',
            onAction: () => _openCreateDialog(context, controller),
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
                title: 'No notices published yet',
                subtitle:
                    'Click Publish Notice to post announcements on the school notice board.',
              );
            }

            return Column(
              children: controller.notices.map((notice) {
                final formattedDate = notice.createdAt.length >= 10
                    ? notice.createdAt.substring(0, 10)
                    : notice.createdAt;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    notice.title,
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
                                        label: notice.priority,
                                        color: _priorityColor(notice.priority),
                                      ),
                                      ErpStatusPill(
                                        label: 'Audience: ${notice.audience}',
                                        color: Colors.teal,
                                      ),
                                      if (formattedDate.isNotEmpty)
                                        ErpStatusPill(
                                          label: formattedDate,
                                          color: Colors.blueGrey,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Delete Notice',
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () async {
                                final confirm = await showErpDeleteDialog(
                                  context: context,
                                  title: 'Delete Notice',
                                  message:
                                      'Remove "${notice.title}" from the notice board?',
                                );
                                if (confirm) {
                                  await controller.deleteNotice(notice.id);
                                }
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          notice.description,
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

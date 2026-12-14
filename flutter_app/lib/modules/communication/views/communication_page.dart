import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/communication_controller.dart';

class CommunicationPage extends StatelessWidget {
  const CommunicationPage({super.key});

  Future<void> _openComposeDialog(
    BuildContext context,
    CommunicationController controller,
  ) async {
    final formKey = GlobalKey<FormState>();
    final targetClassCtrl = TextEditingController();
    final subjectCtrl = TextEditingController();
    final messageCtrl = TextEditingController();
    String recipientGroup = 'All Parents';
    String channel = 'In-App';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Send Communication'),
          content: SizedBox(
            width: 460,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    value: recipientGroup,
                    decoration:
                        const InputDecoration(labelText: 'Recipient Group'),
                    items: const [
                      'All Parents',
                      'All Teachers',
                      'Class Specific',
                      'Staff',
                    ]
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => recipientGroup = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  if (recipientGroup == 'Class Specific') ...[
                    TextFormField(
                      controller: targetClassCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Target Class / Section *',
                        hintText: 'e.g. Grade 8-A',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                  ],
                  DropdownButtonFormField<String>(
                    value: channel,
                    decoration: const InputDecoration(labelText: 'Channel'),
                    items: const ['In-App', 'Announcement']
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => channel = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: subjectCtrl,
                    decoration: const InputDecoration(labelText: 'Subject *'),
                    validator: (v) =>
                        (v == null || v.trim().length < 2) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: messageCtrl,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Message *',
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
                final ok = await controller.sendMessage({
                  'recipientGroup': recipientGroup,
                  'channel': channel,
                  'targetClass': recipientGroup == 'Class Specific'
                      ? targetClassCtrl.text.trim()
                      : '',
                  'subject': subjectCtrl.text.trim(),
                  'message': messageCtrl.text.trim(),
                });
                if (ok && ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Send Message'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<CommunicationController>()
        ? Get.find<CommunicationController>()
        : Get.put(CommunicationController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'Communication',
            subtitle:
                'Send targeted in-app broadcasts and announcements to parents, teachers, and staff.',
            icon: Icons.chat_bubble_outline,
            onRefresh: controller.fetchMessages,
            actionLabel: 'Compose Message',
            onAction: () => _openComposeDialog(context, controller),
          ),
          const SizedBox(height: 18),
          Obx(() {
            if (controller.errorMessage.value.isNotEmpty) {
              return ErpErrorBanner(
                message: controller.errorMessage.value,
                onRetry: controller.fetchMessages,
              );
            }
            if (controller.isLoading.value && controller.messages.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                ),
              );
            }
            if (controller.messages.isEmpty) {
              return const ErpEmptyState(
                icon: Icons.chat_bubble_outline,
                title: 'No broadcasts sent yet',
                subtitle:
                    'Click Compose Message to send a school update to parents, teachers, or classes.',
              );
            }

            return Column(
              children: controller.messages.map((item) {
                final formattedDate = item.sentAt.length >= 10
                    ? item.sentAt.substring(0, 10)
                    : item.sentAt;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.subject,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ),
                            if (formattedDate.isNotEmpty)
                              Text(
                                formattedDate,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            ErpStatusPill(
                              label: item.recipientGroup,
                              color: AppTheme.primary,
                            ),
                            ErpStatusPill(
                              label: item.channel,
                              color: Colors.indigo,
                            ),
                            if (item.targetClass.isNotEmpty)
                              ErpStatusPill(
                                label: item.targetClass,
                                color: Colors.teal,
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          item.message,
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

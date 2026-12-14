import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import '../controllers/google_drive_controller.dart';

class GoogleDrivePage extends StatelessWidget {
  const GoogleDrivePage({super.key});

  Future<void> _startConnect(
    BuildContext context,
    GoogleDriveController controller,
  ) async {
    final url = await controller.generateConnectUrl();
    if (url == null || !context.mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Connect School Google Drive'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Open this secure Google authorization link in your browser to grant Drive access, then click Refresh Status:',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            SelectableText(
              url,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: url));
              Get.snackbar(
                'Copied',
                'Google authorization link copied to clipboard.',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            icon: const Icon(Icons.copy, size: 16),
            label: const Text('Copy Link'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              controller.fetchStatus();
            },
            child: const Text('Refresh Status'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDisconnect(
    BuildContext context,
    GoogleDriveController controller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Disconnect Google Drive?'),
        content: const Text(
          'Files already saved inside Google Drive will remain intact and will NOT be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Disconnect'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await controller.disconnectDrive();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<GoogleDriveController>()
        ? Get.find<GoogleDriveController>()
        : Get.put(GoogleDriveController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Google Drive Integration',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Manage school Google Drive storage for branding images, documents, and student files.',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Refresh status',
                    onPressed: controller.fetchStatus,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Obx(() {
                if (controller.isLoadingStatus.value &&
                    controller.driveStatus.value == null) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  );
                }

                final status = controller.driveStatus.value;
                final connected = status?.connected == true;

                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            connected
                                ? Icons.cloud_done_outlined
                                : Icons.cloud_off_outlined,
                            color: connected ? Colors.green : Colors.orange,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              connected
                                  ? 'Google Drive Connected'
                                  : 'Google Drive Not Connected',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        connected
                            ? 'Account: ${status?.accountEmail ?? 'Connected account'}'
                            : 'Connect your school Google account to store school branding, documents, and student files securely.',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      if (controller.errorMessage.value.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(
                          controller.errorMessage.value,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 13,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          if (!connected)
                            ElevatedButton.icon(
                              onPressed: () => _startConnect(context, controller),
                              icon: const Icon(Icons.link),
                              label: const Text('Connect Google Drive'),
                            ),
                          if (connected)
                            OutlinedButton.icon(
                              onPressed: controller.isDisconnecting.value
                                  ? null
                                  : () => _confirmDisconnect(
                                        context,
                                        controller,
                                      ),
                              icon: const Icon(
                                Icons.link_off,
                                color: Colors.red,
                              ),
                              label: Text(
                                controller.isDisconnecting.value
                                    ? 'Disconnecting...'
                                    : 'Disconnect',
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

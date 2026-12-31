import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/google_drive_controller.dart';

class GoogleDrivePage extends StatefulWidget {
  const GoogleDrivePage({super.key});

  @override
  State<GoogleDrivePage> createState() => _GoogleDrivePageState();
}

class _GoogleDrivePageState extends State<GoogleDrivePage> {
  AppLifecycleListener? _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: () {
        if (Get.isRegistered<GoogleDriveController>()) {
          Get.find<GoogleDriveController>().fetchStatus();
        }
      },
    );
  }

  @override
  void dispose() {
    _lifecycleListener?.dispose();
    super.dispose();
  }

  Future<void> _startConnect(
    BuildContext context,
    GoogleDriveController controller,
  ) async {
    final launched = await controller.connectDirectly();
    if (!launched &&
        context.mounted &&
        controller.errorMessage.value.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(controller.errorMessage.value)),
      );
    }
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
          OutlinedButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.danger,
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
          constraints: const BoxConstraints(maxWidth: 880),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ErpPageHeader(
                title: 'Google Drive Integration',
                subtitle:
                    'Manage school Google Drive storage for branding images, documents, and student files.',
                icon: Icons.cloud_done_rounded,
                onRefresh: controller.fetchStatus,
              ),
              const SizedBox(height: 22),
              Obx(() {
                if (controller.isLoadingStatus.value &&
                    controller.driveStatus.value == null) {
                  return Container(
                    decoration: AppTheme.elevatedCardDecoration,
                    padding: const EdgeInsets.all(36),
                    child: const Center(child: CircularProgressIndicator()),
                  );
                }

                final status = controller.driveStatus.value;
                final connected = status?.connected == true;
                final statusColor =
                    connected ? AppTheme.success : AppTheme.warning;

                return Container(
                  width: double.infinity,
                  decoration: AppTheme.elevatedCardDecoration,
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: connected
                                ? [
                                    const Color(0xFF064E3B),
                                    const Color(0xFF059669),
                                  ]
                                : [
                                    const Color(0xFF1E1B4B),
                                    const Color(0xFF2563EB),
                                  ],
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.16),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                connected
                                    ? Icons.cloud_done_rounded
                                    : Icons.cloud_off_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    connected
                                        ? 'Google Drive Connected'
                                        : 'Google Drive Not Connected',
                                    style: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    connected
                                        ? 'Account: ${status?.accountEmail ?? 'Connected account'}'
                                        : 'Connect your school Google account to store school branding, documents, and student files securely.',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.86),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                ErpStatusPill(
                                  label: connected ? 'Active Vault' : 'Setup Pending',
                                  color: statusColor,
                                ),
                                const ErpStatusPill(
                                  label: 'Least-Privilege Scope (drive.file)',
                                  color: AppTheme.indigo,
                                ),
                                const ErpStatusPill(
                                  label: 'Encrypted OAuth 2.0',
                                  color: AppTheme.sky,
                                ),
                              ],
                            ),
                            if (controller.errorMessage.value.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              ErpErrorBanner(
                                message: controller.errorMessage.value,
                                onRetry: controller.fetchStatus,
                              ),
                            ],
                            const SizedBox(height: 22),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                if (!connected)
                                  ElevatedButton.icon(
                                    onPressed: controller.isConnecting.value
                                        ? null
                                        : () => _startConnect(
                                              context,
                                              controller,
                                            ),
                                    icon: controller.isConnecting.value
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Icon(Icons.link_rounded),
                                    label: Text(
                                      controller.isConnecting.value
                                          ? 'Connecting...'
                                          : 'Connect Google Drive',
                                    ),
                                  ),
                                if (connected)
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppTheme.danger,
                                      side: BorderSide(
                                        color:
                                            AppTheme.danger.withOpacity(0.4),
                                      ),
                                    ),
                                    onPressed: controller.isDisconnecting.value
                                        ? null
                                        : () => _confirmDisconnect(
                                              context,
                                              controller,
                                            ),
                                    icon: const Icon(Icons.link_off_rounded),
                                    label: Text(
                                      controller.isDisconnecting.value
                                          ? 'Disconnecting...'
                                          : 'Disconnect',
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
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

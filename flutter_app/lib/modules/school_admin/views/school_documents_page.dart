import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import '../controllers/google_drive_controller.dart';
import '../models/google_drive_models.dart';

class SchoolDocumentsPage extends StatelessWidget {
  const SchoolDocumentsPage({super.key});

  Future<void> _confirmDelete(
    BuildContext context,
    GoogleDriveController controller,
    SchoolDocumentItem doc,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Document?'),
        content: Text('Delete "${doc.name}" from Google Drive?'),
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
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await controller.deleteDocument(doc);
    }
  }

  String _formatBytes(String raw) {
    final val = int.tryParse(raw) ?? 0;
    if (val >= 1024 * 1024) {
      return '${(val / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    if (val >= 1024) {
      return '${(val / 1024).toStringAsFixed(1)} KB';
    }
    return '$val B';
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
          constraints: const BoxConstraints(maxWidth: 960),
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
                          'School Documents',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Official school circulars, policies, and records stored in your connected Google Drive.',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Refresh documents',
                    onPressed: controller.fetchDocuments,
                    icon: const Icon(Icons.refresh),
                  ),
                  const SizedBox(width: 8),
                  Obx(
                    () => ElevatedButton.icon(
                      onPressed: controller.isUploadingDoc.value
                          ? null
                          : controller.pickAndUploadDocument,
                      icon: controller.isUploadingDoc.value
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.upload_file_outlined),
                      label: Text(
                        controller.isUploadingDoc.value
                            ? 'Uploading...'
                            : 'Upload Document',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Obx(() {
                if (controller.isLoadingDocs.value &&
                    controller.documents.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(36),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  );
                }

                if (controller.errorMessage.value.isNotEmpty &&
                    controller.documents.isEmpty) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              controller.errorMessage.value,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: controller.fetchDocuments,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (controller.documents.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(
                        child: Text(
                          'No documents uploaded yet. Click Upload Document to add PDF, Word, Excel, PowerPoint, TXT, or CSV files (up to 20 MB).',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ),
                    ),
                  );
                }

                return Card(
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: controller.documents.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final doc = controller.documents[index];
                      return ListTile(
                        leading: const Icon(
                          Icons.description_outlined,
                          color: AppTheme.primary,
                        ),
                        title: Text(
                          doc.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${doc.mimeType} • ${_formatBytes(doc.sizeBytes)}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Download',
                              icon: const Icon(Icons.download_outlined),
                              onPressed: () =>
                                  controller.downloadDocument(doc),
                            ),
                            IconButton(
                              tooltip: 'Delete',
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () =>
                                  _confirmDelete(context, controller, doc),
                            ),
                          ],
                        ),
                      );
                    },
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

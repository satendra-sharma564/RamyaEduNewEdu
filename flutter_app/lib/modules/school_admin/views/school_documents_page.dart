import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/google_drive_controller.dart';
import '../models/google_drive_models.dart';

class SchoolDocumentsPage extends StatelessWidget {
  const SchoolDocumentsPage({super.key});

  Future<void> _confirmDelete(
    BuildContext context,
    GoogleDriveController controller,
    SchoolDocumentItem doc,
  ) async {
    final confirmed = await showErpDeleteDialog(
      context: context,
      title: 'Delete Document?',
      message: 'Delete "${doc.name}" from Google Drive?',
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
          constraints: const BoxConstraints(maxWidth: 980),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: AppTheme.elevatedCardDecoration,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxWidth < 600;
                    final leading = Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryActionGradient,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Icon(
                            Icons.folder_copy_rounded,
                            color: Colors.white,
                            size: 25,
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'School Documents',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              SizedBox(height: 4),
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
                      ],
                    );

                    final actions = Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceMuted,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: IconButton(
                            tooltip: 'Refresh documents',
                            onPressed: controller.fetchDocuments,
                            icon: const Icon(Icons.refresh_rounded),
                          ),
                        ),
                        const SizedBox(width: 10),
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
                                : const Icon(Icons.upload_file_rounded),
                            label: Text(
                              controller.isUploadingDoc.value
                                  ? 'Uploading...'
                                  : 'Upload Document',
                            ),
                          ),
                        ),
                      ],
                    );

                    if (compact) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          leading,
                          const SizedBox(height: 14),
                          Align(
                            alignment: Alignment.centerRight,
                            child: actions,
                          ),
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: leading),
                        const SizedBox(width: 16),
                        actions,
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 22),
              Obx(() {
                if (controller.isLoadingDocs.value &&
                    controller.documents.isEmpty) {
                  return Container(
                    decoration: AppTheme.elevatedCardDecoration,
                    padding: const EdgeInsets.all(36),
                    child: const Center(child: CircularProgressIndicator()),
                  );
                }

                if (controller.errorMessage.value.isNotEmpty &&
                    controller.documents.isEmpty) {
                  return ErpErrorBanner(
                    message: controller.errorMessage.value,
                    onRetry: controller.fetchDocuments,
                  );
                }

                if (controller.documents.isEmpty) {
                  return const ErpEmptyState(
                    icon: Icons.folder_open_rounded,
                    title: 'No Documents Found',
                    subtitle:
                        'No documents uploaded yet. Click Upload Document to add PDF, Word, Excel, PowerPoint, TXT, or CSV files (up to 20 MB).',
                  );
                }

                return Container(
                  decoration: AppTheme.elevatedCardDecoration,
                  clipBehavior: Clip.antiAlias,
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: controller.documents.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final doc = controller.documents[index];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 6,
                        ),
                        leading: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppTheme.indigo.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: const Icon(
                            Icons.description_rounded,
                            color: AppTheme.indigo,
                          ),
                        ),
                        title: Text(
                          doc.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          '${doc.mimeType} • ${_formatBytes(doc.sizeBytes)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Download',
                              icon: const Icon(
                                Icons.download_rounded,
                                color: AppTheme.indigo,
                              ),
                              onPressed: () => controller.downloadDocument(doc),
                            ),
                            IconButton(
                              tooltip: 'Delete',
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: AppTheme.danger,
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

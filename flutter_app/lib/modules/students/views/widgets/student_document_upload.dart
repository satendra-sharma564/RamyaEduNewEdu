import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StudentDocumentUpload extends StatefulWidget {
  final String title;
  final String subtitle;
  final List<String> allowedExtensions;
  final ValueChanged<PlatformFile?> onSelected;
  final int maxSizeMB;
  final bool clearSelection;

  const StudentDocumentUpload({
    super.key,
    required this.title,
    required this.subtitle,
    required this.allowedExtensions,
    required this.onSelected,
    this.maxSizeMB = 5,
    this.clearSelection = false,
  });

  @override
  State<StudentDocumentUpload> createState() => _StudentDocumentUploadState();
}

class _StudentDocumentUploadState extends State<StudentDocumentUpload> {
  PlatformFile? selectedFile;
  @override
  void didUpdateWidget(covariant StudentDocumentUpload oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (selectedFile != null) {
      setState(() => selectedFile = null);
    }
  }

  // Future<void> pickFile() async {
  //   final result = await FilePicker.platform.pickFiles(
  //     type: FileType.custom,
  //     allowedExtensions: widget.allowedExtensions,
  //     withData: true,
  //   );

  //   if (result != null && result.files.isNotEmpty) {
  //     setState(() => selectedFile = result.files.first);
  //     widget.onSelected(selectedFile);
  //   }
  // }

  Future<void> pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: widget.allowedExtensions,
      withData: true,
    );

    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;

    if (file.size > widget.maxSizeMB * 1024 * 1024) {
      Get.snackbar(
        'File Too Large',
        'Maximum allowed size is ${widget.maxSizeMB} MB.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    setState(() => selectedFile = file);
    widget.onSelected(file);
  }

  String get fileSize {
    final bytes = selectedFile?.size ?? 0;
    return bytes < 1024 * 1024
        ? '${(bytes / 1024).toStringAsFixed(1)} KB'
        : '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final selected = selectedFile != null;

    return InkWell(
      onTap: pickFile,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF0FDF4) : const Color(0xFFF8FAFC),
          border: Border.all(
            color: selected ? const Color(0xFF86EFAC) : const Color(0xFFE5EAF1),
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.check_circle_outline
                  : Icons.cloud_upload_outlined,
              size: 32,
              color:
                  selected ? const Color(0xFF16A34A) : const Color(0xFF2563EB),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    selected ? selectedFile!.name : widget.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    selected
                        ? '$fileSize • Selected successfully'
                        : widget.subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              selected ? 'Change' : 'Upload',
              style: const TextStyle(
                color: Color(0xFF2563EB),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: Color(0xFF2563EB),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

import 'student_form_section.dart';
import 'student_document_upload.dart';

class StudentDocumentsSection extends StatelessWidget {
  final ValueChanged<PlatformFile?> onPhotoSelected;
  final ValueChanged<PlatformFile?> onCertificateSelected;

  final Uint8List? photoBytes;
  final Uint8List? certificateBytes;
  final String certificateName;
  final String certificateExtension;

  const StudentDocumentsSection({
    super.key,
    required this.onPhotoSelected,
    required this.onCertificateSelected,
    this.photoBytes,
    this.certificateBytes,
    this.certificateName = '',
    this.certificateExtension = '',
  });

  @override
  Widget build(BuildContext context) {
    return StudentFormSection(
      title: 'Student Documents',
      subtitle: 'Upload photo and birth certificate',
      icon: Icons.folder_open_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StudentDocumentUpload(
            title: 'Student Photo',
            subtitle: 'JPG, JPEG or PNG',
            allowedExtensions: const ['jpg', 'jpeg', 'png'],
            maxSizeMB: 5,
            onSelected: onPhotoSelected,
            clearSelection: photoBytes == null,
          ),
          if (photoBytes != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.memory(
                photoBytes!,
                height: 130,
                width: 130,
                fit: BoxFit.cover,
              ),
            ),
            TextButton.icon(
              onPressed: () => onPhotoSelected(null),
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              label: const Text(
                'Remove Photo',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
          const SizedBox(height: 20),
          StudentDocumentUpload(
            title: 'Birth Certificate',
            subtitle: 'PDF, JPG or PNG',
            allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
            maxSizeMB: 10,
            onSelected: onCertificateSelected,
            clearSelection: certificateBytes == null,
          ),
          if (certificateBytes != null) ...[
            const SizedBox(height: 12),
            if (certificateExtension == 'pdf')
              SizedBox(
                height: 350,
                child: PdfViewer.data(
                  certificateBytes!,
                  sourceName: certificateName.isEmpty
                      ? 'birth_certificate.pdf'
                      : certificateName,
                ),
              )
            else
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.memory(
                  certificateBytes!,
                  height: 220,
                  fit: BoxFit.contain,
                ),
              ),
            const SizedBox(height: 8),
            Text(certificateName),
            TextButton.icon(
              onPressed: () => onCertificateSelected(null),
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              label: const Text(
                'Remove Certificate',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

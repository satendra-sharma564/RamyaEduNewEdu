import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:public_file_saver/public_file_saver.dart';

import '../controllers/student_controller.dart';
import '../models/student_model.dart';

class StudentDetailsScreen extends StatefulWidget {
  final StudentModel student;

  const StudentDetailsScreen({
    super.key,
    required this.student,
    required bool isEditing,
  });

  @override
  State<StudentDetailsScreen> createState() => _StudentDetailsScreenState();
}

class _StudentDetailsScreenState extends State<StudentDetailsScreen> {
  late StudentModel student;
  bool _loadingDocs = false;

  @override
  void initState() {
    super.initState();
    student = widget.student;
    _loadRemoteDocumentsIfNeeded();
  }

  Future<void> _loadRemoteDocumentsIfNeeded() async {
    final needsPhoto =
        student.photoBytes == null && student.photoFileId.isNotEmpty;
    final needsCert = student.birthCertificateBytes == null &&
        student.birthCertificateFileId.isNotEmpty;
    if ((!needsPhoto && !needsCert) || !Get.isRegistered<StudentController>()) {
      return;
    }

    setState(() => _loadingDocs = true);
    try {
      final hydrated =
          await Get.find<StudentController>().loadStudentDocumentPreviews(
        student,
      );
      if (mounted) {
        setState(() => student = hydrated);
      }
    } finally {
      if (mounted) {
        setState(() => _loadingDocs = false);
      }
    }
  }

  Widget _info(String title, String value, IconData icon) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title, style: const TextStyle(fontSize: 12)),
      subtitle: Text(
        value.isEmpty ? 'Not provided' : value,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }

  Future<void> _downloadCertificate(BuildContext context) async {
    final originalBytes = student.birthCertificateBytes;

    if (originalBytes == null || originalBytes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Certificate file not found')),
      );
      return;
    }

    final extension = student.birthCertificateExtension.toLowerCase();

    final fileName = student.birthCertificateName.isNotEmpty
        ? student.birthCertificateName
        : 'birth_certificate.${extension.isEmpty ? 'pdf' : extension}';

    final mimeType = extension == 'pdf'
        ? 'application/pdf'
        : extension == 'png'
            ? 'image/png'
            : 'image/jpeg';

    try {
      // Create a fresh copy for Chrome download.
      final safeBytes = Uint8List.fromList(originalBytes);

      final result = await PublicFileSaver().save(
        bytes: safeBytes,
        fileName: fileName,
        mimeType: mimeType,
      );

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result?.isSuccess == true
                ? 'Certificate downloaded successfully!'
                : 'Download cancelled or failed.',
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Download failed: $e')),
      );
    }
  }

  void _openCertificate(BuildContext context) {
    final originalBytes = student.birthCertificateBytes;

    if (originalBytes == null || originalBytes.isEmpty) return;

    final extension = student.birthCertificateExtension.toLowerCase();

    if (extension == 'pdf') {
      // Keep original bytes safe from PDF viewer buffer transfer.
      final safeBytes = Uint8List.fromList(originalBytes);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(
              title: const Text('Birth Certificate'),
            ),
            body: PdfViewer.data(
              safeBytes,
              sourceName: student.birthCertificateName.isEmpty
                  ? 'birth-certificate.pdf'
                  : student.birthCertificateName,
            ),
          ),
        ),
      );
    } else if (['jpg', 'jpeg', 'png'].contains(extension)) {
      showDialog(
        context: context,
        builder: (_) => Dialog(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Image.memory(
              Uint8List.fromList(originalBytes),
              fit: BoxFit.contain,
            ),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unsupported certificate format'),
        ),
      );
    }
  }

  Widget _documentsSection(BuildContext context) {
    final bytes = student.birthCertificateBytes;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Documents',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (_loadingDocs)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: LinearProgressIndicator(),
              ),
            if (student.photoBytes != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  Uint8List.fromList(student.photoBytes!),
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.contain,
                ),
              ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                bytes == null
                    ? Icons.description_outlined
                    : student.birthCertificateExtension == 'pdf'
                        ? Icons.picture_as_pdf
                        : Icons.image_outlined,
                color: Colors.blue,
                size: 30,
              ),
              title: const Text('Birth Certificate'),
              subtitle: Text(
                bytes == null
                    ? 'Not uploaded'
                    : '${student.birthCertificateName} '
                        '(${student.birthCertificateExtension.toUpperCase()})',
              ),
              trailing: bytes == null
                  ? const Icon(Icons.remove_circle_outline)
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'View Certificate',
                          icon: const Icon(Icons.visibility_outlined),
                          onPressed: () => _openCertificate(context),
                        ),
                        IconButton(
                          tooltip: 'Download Certificate',
                          icon: const Icon(Icons.download_outlined),
                          onPressed: () => _downloadCertificate(context),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Card(
              child: SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 48,
                        backgroundColor: Colors.blue.shade50,
                        backgroundImage: student.photoBytes != null
                            ? MemoryImage(student.photoBytes!)
                            : null,
                        child: student.photoBytes == null
                            ? const Icon(
                                Icons.person,
                                size: 55,
                                color: Colors.blue,
                              )
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        student.name,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text('Admission No: ${student.admissionNo}'),
                      Text('${student.className} - ${student.section}'),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _section('Personal Information', [
              _info('Date of Birth', student.dob, Icons.calendar_today),
              _info('Gender', student.gender, Icons.person_outline),
            ]),
            _section('Academic Information', [
              _info('Admission No', student.admissionNo, Icons.badge),
              _info('Class', student.className, Icons.school),
              _info('Section', student.section, Icons.groups),
              _info('Status', student.status, Icons.verified_user),
            ]),
            _section('Parent Information', [
              _info('Father Name', student.fatherName, Icons.person),
              _info('Mother Name', student.motherName, Icons.person_outline),
            ]),
            _section('Contact & Address', [
              _info('Phone', student.phone, Icons.phone),
              _info('Email', student.email, Icons.email),
              _info('Address', student.address, Icons.location_on),
              _info('City', student.city, Icons.location_city),
              _info('PIN Code', student.pinCode, Icons.pin),
            ]),
            _documentsSection(context),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

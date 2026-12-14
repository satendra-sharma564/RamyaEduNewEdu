import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import '../controllers/add_student_controller.dart';
import '../controllers/student_controller.dart';
import '../models/student_model.dart';
import 'widgets/academic_details_section.dart';
import 'widgets/address_details_section.dart';
import 'widgets/parent_details_section.dart';
import 'widgets/personal_details_section.dart';
import 'widgets/student_documents_section.dart';

class StudentAdmissionForm extends StatefulWidget {
  final StudentModel? student;
  final AddStudentController? controllerOverride;

  const StudentAdmissionForm({
    super.key,
    this.student,
    this.controllerOverride,
  });

  @override
  State<StudentAdmissionForm> createState() => _StudentAdmissionFormState();
}

class _StudentAdmissionFormState extends State<StudentAdmissionForm> {
  late final AddStudentController controller;
  late final bool _ownsController;

  PlatformFile? studentPhoto;
  PlatformFile? birthCertificate;

  @override
  void initState() {
    super.initState();
    if (widget.controllerOverride != null) {
      controller = widget.controllerOverride!;
      _ownsController = false;
    } else {
      if (Get.isRegistered<AddStudentController>()) {
        Get.delete<AddStudentController>(force: true);
      }
      controller = Get.put(
        AddStudentController(student: widget.student),
      );
      _ownsController = true;
    }
    _hydrateExistingDocuments();
  }

  @override
  void dispose() {
    if (_ownsController && Get.isRegistered<AddStudentController>()) {
      Get.delete<AddStudentController>(force: true);
    }
    super.dispose();
  }

  Future<void> _hydrateExistingDocuments() async {
    final s = widget.student;
    if (s == null) return;
    if ((s.photoBytes == null && s.photoFileId.isNotEmpty) ||
        (s.birthCertificateBytes == null &&
            s.birthCertificateFileId.isNotEmpty)) {
      if (!Get.isRegistered<StudentController>()) return;
      final hydrated =
          await Get.find<StudentController>().loadStudentDocumentPreviews(s);
      if (!mounted) return;
      setState(() {
        controller.photoBytes ??= hydrated.photoBytes;
        controller.birthCertificateBytes ??= hydrated.birthCertificateBytes;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.student != null;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Student' : 'Add New Student'),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: Form(
        key: controller.formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withOpacity(0.10),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.person_add_alt_1_outlined,
                              color: AppTheme.primary,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isEditing
                                      ? 'Update Student Details'
                                      : 'Student Admission',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isEditing
                                      ? 'Review and update student enrollment information below.'
                                      : 'Complete personal, academic, parent, address, and document details.',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  PersonalDetailsSection(controller: controller),
                  const SizedBox(height: 18),
                  AcademicDetailsSection(controller: controller),
                  const SizedBox(height: 18),
                  ParentDetailsSection(controller: controller),
                  const SizedBox(height: 18),
                  AddressDetailsSection(controller: controller),
                  const SizedBox(height: 18),
                  StudentDocumentsSection(
                    photoBytes: controller.photoBytes,
                    certificateBytes: controller.birthCertificateBytes,
                    certificateName: controller.birthCertificateName,
                    certificateExtension: controller.birthCertificateExtension,
                    onPhotoSelected: (file) {
                      controller.setStudentPhoto(file);
                      setState(() => studentPhoto = file);
                    },
                    onCertificateSelected: (file) {
                      controller.setBirthCertificate(file);
                      setState(() => birthCertificate = file);
                    },
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Fields marked with * are required for enrollment.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ),
                          OutlinedButton(
                            onPressed: () => Get.back(),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 14,
                              ),
                            ),
                            child: const Text('Cancel'),
                          ),
                          const SizedBox(width: 12),
                          Obx(
                            () => ElevatedButton.icon(
                              onPressed: controller.isSaving.value
                                  ? null
                                  : controller.saveStudent,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 14,
                                ),
                              ),
                              icon: controller.isSaving.value
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.save_outlined),
                              label: Text(
                                controller.isSaving.value
                                    ? 'Saving...'
                                    : (isEditing
                                        ? 'Update Student'
                                        : 'Save Student'),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

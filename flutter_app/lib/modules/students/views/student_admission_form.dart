import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';

import '../models/student_model.dart';
import '../controllers/add_student_controller.dart';

import 'widgets/personal_details_section.dart';
import 'widgets/academic_details_section.dart';
import 'widgets/parent_details_section.dart';
import 'widgets/address_details_section.dart';
import 'widgets/student_documents_section.dart';

class StudentAdmissionForm extends StatefulWidget {
  final StudentModel? student;

  const StudentAdmissionForm({
    super.key,
    this.student,
  });

  @override
  State<StudentAdmissionForm> createState() => _StudentAdmissionFormState();
}

class _StudentAdmissionFormState extends State<StudentAdmissionForm> {
  late final AddStudentController controller;

  PlatformFile? studentPhoto;
  PlatformFile? birthCertificate;

  @override
  void initState() {
    super.initState();
    controller = Get.put(
      AddStudentController(student: widget.student),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.student != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Student' : 'Add New Student'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF172B4D),
        elevation: 0,
      ),
      body: Form(
        key: controller.formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEditing ? 'Update Student Details' : 'Student Admission',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF172B4D),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isEditing
                        ? 'Update the student information below.'
                        : 'Fill in the details to register a new student.',
                    style: const TextStyle(color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 24),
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
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: () => Get.back(),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: controller.saveStudent,
                        icon: const Icon(Icons.save_outlined),
                        label: Text(
                          isEditing ? 'Update Student' : 'Save Student',
                        ),
                      ),
                    ],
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

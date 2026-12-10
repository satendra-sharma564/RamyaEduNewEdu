import 'package:flutter/material.dart';
import '../../controllers/add_student_controller.dart';
import 'student_form_section.dart';
import 'student_form_field.dart';
import 'student_dropdown.dart';

class AcademicDetailsSection extends StatelessWidget {
  final AddStudentController controller;

  const AcademicDetailsSection({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return StudentFormSection(
      title: 'Academic Details',
      subtitle: 'Student admission and class information',
      icon: Icons.school_outlined,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth >= 600
              ? (constraints.maxWidth - 16) / 2
              : constraints.maxWidth;

          return Wrap(
            spacing: 16,
            runSpacing: 18,
            children: [
              SizedBox(
                width: width,
                child: StudentFormField(
                  label: 'Admission Number',
                  hint: 'Enter admission number',
                  controller: controller.admissionNo,
                  icon: Icons.badge_outlined,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Admission number is required'
                      : null,
                ),
              ),
              SizedBox(
                width: width,
                child: StudentDropdown(
                  label: 'Class',
                  hint: 'Select class',
                  value: controller.className.value.isEmpty
                      ? null
                      : controller.className.value,
                  items: controller.classes,
                  onChanged: (value) =>
                      controller.className.value = value ?? '',
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please select class'
                      : null,
                ),
              ),
              SizedBox(
                width: width,
                child: StudentDropdown(
                  label: 'Section',
                  hint: 'Select section',
                  value: controller.section.value.isEmpty
                      ? null
                      : controller.section.value,
                  items: controller.sections,
                  onChanged: (value) => controller.section.value = value ?? '',
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please select section'
                      : null,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

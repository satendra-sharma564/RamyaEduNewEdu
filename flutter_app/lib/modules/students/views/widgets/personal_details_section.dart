import 'package:flutter/material.dart';

import '../../controllers/add_student_controller.dart';
import 'student_dropdown.dart';
import 'student_form_field.dart';
import 'student_form_section.dart';

class PersonalDetailsSection extends StatelessWidget {
  final AddStudentController controller;

  const PersonalDetailsSection({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return StudentFormSection(
      title: 'Personal Details',
      subtitle: 'Enter student personal information',
      icon: Icons.person_outline,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth >= 820
              ? (constraints.maxWidth - 32) / 3
              : constraints.maxWidth >= 560
                  ? (constraints.maxWidth - 16) / 2
                  : constraints.maxWidth;

          return Wrap(
            spacing: 16,
            runSpacing: 18,
            children: [
              SizedBox(
                width: width,
                child: StudentFormField(
                  label: 'Student Name *',
                  hint: 'Enter full name',
                  controller: controller.name,
                  icon: Icons.person_outline,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Name is required'
                      : null,
                ),
              ),
              SizedBox(
                width: width,
                child: StudentFormField(
                  label: 'Date of Birth *',
                  hint: 'Select date of birth',
                  controller: controller.dob,
                  icon: Icons.calendar_today_outlined,
                  readOnly: true,
                  onTap: () => controller.selectDob(context),
                  validator: controller.validateDob,
                ),
              ),
              SizedBox(
                width: width,
                child: StudentDropdown(
                  label: 'Gender *',
                  hint: 'Select gender',
                  icon: Icons.wc_outlined,
                  value: controller.gender.value.isEmpty
                      ? null
                      : controller.gender.value,
                  items: const ['Male', 'Female', 'Other'],
                  onChanged: (value) => controller.gender.value = value ?? '',
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please select gender'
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

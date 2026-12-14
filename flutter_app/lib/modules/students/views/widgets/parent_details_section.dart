import 'package:flutter/material.dart';
import '../../controllers/add_student_controller.dart';
import 'student_form_section.dart';
import 'student_form_field.dart';

class ParentDetailsSection extends StatelessWidget {
  final AddStudentController controller;

  const ParentDetailsSection({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return StudentFormSection(
      title: 'Parent Details',
      subtitle: 'Enter parent and contact information',
      icon: Icons.family_restroom,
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
                  label: 'Father Name',
                  hint: 'Enter father name',
                  controller: controller.fatherName,
                  icon: Icons.person_outline,
                ),
              ),
              SizedBox(
                width: width,
                child: StudentFormField(
                  label: 'Mother Name',
                  hint: 'Enter mother name',
                  controller: controller.motherName,
                  icon: Icons.person_outline,
                ),
              ),
              SizedBox(
                width: width,
                child: StudentFormField(
                  label: 'Mobile Number *',
                  hint: 'Enter 10 digit mobile number',
                  controller: controller.phone,
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Mobile number is required';
                    }
                    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(value.trim())) {
                      return 'Enter valid 10 digit mobile number';
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(
                width: width,
                child: StudentFormField(
                  label: 'Email Address',
                  hint: 'Enter email address',
                  controller: controller.email,
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return null;
                    }
                    if (!RegExp(
                      r'^[\w.+-]+@[\w-]+\.[\w.-]+$',
                    ).hasMatch(value.trim())) {
                      return 'Enter valid email address';
                    }
                    return null;
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

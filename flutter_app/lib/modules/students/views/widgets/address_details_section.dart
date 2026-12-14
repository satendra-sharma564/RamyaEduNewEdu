import 'package:flutter/material.dart';
import '../../controllers/add_student_controller.dart';
import 'student_form_section.dart';
import 'student_form_field.dart';

class AddressDetailsSection extends StatelessWidget {
  final AddStudentController controller;

  const AddressDetailsSection({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return StudentFormSection(
      title: 'Address Details',
      subtitle: 'Enter student residential address',
      icon: Icons.location_on_outlined,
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
                width: constraints.maxWidth,
                child: StudentFormField(
                  label: 'Full Address *',
                  hint: 'House number, street, area',
                  controller: controller.address,
                  icon: Icons.home_outlined,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Address is required'
                      : null,
                ),
              ),
              SizedBox(
                width: width,
                child: StudentFormField(
                  label: 'City *',
                  hint: 'Enter city',
                  controller: controller.city,
                  icon: Icons.location_city_outlined,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'City is required'
                      : null,
                ),
              ),
              SizedBox(
                width: width,
                child: StudentFormField(
                  label: 'PIN Code *',
                  hint: 'Enter 6 digit PIN code',
                  controller: controller.pinCode,
                  icon: Icons.pin_outlined,
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'PIN Code is required';
                    }
                    if (!RegExp(r'^[1-9][0-9]{5}$').hasMatch(value.trim())) {
                      return 'Enter valid 6 digit PIN Code';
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

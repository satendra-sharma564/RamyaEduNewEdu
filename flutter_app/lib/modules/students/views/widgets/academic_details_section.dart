import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import '../../controllers/add_student_controller.dart';
import 'student_dropdown.dart';
import 'student_form_field.dart';
import 'student_form_section.dart';

class AcademicDetailsSection extends StatelessWidget {
  final AddStudentController controller;

  const AcademicDetailsSection({
    super.key,
    required this.controller,
  });

  Widget _modeSwitch({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppTheme.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: AppTheme.primary),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppTheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StudentFormSection(
      title: 'Academic Details',
      subtitle:
          'Select from configured school classes or enter a custom class & section.',
      icon: Icons.school_outlined,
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
            crossAxisAlignment: WrapCrossAlignment.start,
            children: [
              SizedBox(
                width: width,
                child: StudentFormField(
                  label: 'Admission Number *',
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
                child: Obx(() {
                  if (controller.isCustomClass.value) {
                    return StudentFormField(
                      label: 'Custom Class *',
                      hint: 'e.g. Class 11 Science / Playgroup',
                      controller: controller.customClassCtrl,
                      icon: Icons.class_outlined,
                      trailingLabel: _modeSwitch(
                        label: 'Use Dropdown',
                        icon: Icons.list_alt_outlined,
                        onTap: controller.useClassDropdown,
                      ),
                      validator: (value) {
                        final v = (value ?? '').trim();
                        if (v.isEmpty) return 'Please enter class name';
                        if (v.length > 40) return 'Max 40 characters';
                        return null;
                      },
                    );
                  }

                  final items = controller.availableClasses;
                  final current = controller.className.value;
                  return StudentDropdown(
                    label: 'Class *',
                    hint: controller.isLoadingClasses.value
                        ? 'Loading school classes...'
                        : 'Select class',
                    value: current.isEmpty ? null : current,
                    items: items,
                    icon: Icons.class_outlined,
                    customOptionValue: AddStudentController.customOptionToken,
                    customOptionLabel: '+ Enter Custom Class',
                    trailingLabel: _modeSwitch(
                      label: 'Custom',
                      icon: Icons.edit_outlined,
                      onTap: controller.enableCustomClass,
                    ),
                    onChanged: controller.selectClass,
                    validator: (value) {
                      if ((value ?? '').trim().isEmpty) {
                        return 'Please select class';
                      }
                      return null;
                    },
                  );
                }),
              ),
              SizedBox(
                width: width,
                child: Obx(() {
                  if (controller.isCustomSection.value) {
                    return StudentFormField(
                      label: 'Custom Section *',
                      hint: 'e.g. A / Rose / Morning',
                      controller: controller.customSectionCtrl,
                      icon: Icons.grid_view_outlined,
                      trailingLabel: _modeSwitch(
                        label: 'Use Dropdown',
                        icon: Icons.list_alt_outlined,
                        onTap: controller.useSectionDropdown,
                      ),
                      validator: (value) {
                        final v = (value ?? '').trim();
                        if (v.isEmpty) return 'Please enter section';
                        if (v.length > 20) return 'Max 20 characters';
                        return null;
                      },
                    );
                  }

                  final items = controller.availableSections;
                  final current = controller.section.value;
                  return StudentDropdown(
                    label: 'Section *',
                    hint: 'Select section',
                    value: current.isEmpty ? null : current,
                    items: items,
                    icon: Icons.grid_view_outlined,
                    customOptionValue: AddStudentController.customOptionToken,
                    customOptionLabel: '+ Enter Custom Section',
                    trailingLabel: _modeSwitch(
                      label: 'Custom',
                      icon: Icons.edit_outlined,
                      onTap: controller.enableCustomSection,
                    ),
                    onChanged: controller.selectSection,
                    validator: (value) {
                      if ((value ?? '').trim().isEmpty) {
                        return 'Please select section';
                      }
                      return null;
                    },
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/modules/school_admin/models/school_profile_model.dart';

import 'profile_card_widget.dart';

class SchoolDetailsWidget extends StatelessWidget {
  final SchoolProfileModel school;

  const SchoolDetailsWidget({
    super.key,
    required this.school,
  });

  @override
  Widget build(BuildContext context) {
    return ProfileCardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.school_outlined,
                color: AppTheme.accent,
                size: 23,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'School Details',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          _SchoolInfoRow(
            icon: Icons.business_outlined,
            label: 'School Name',
            value: school.schoolName,
          ),
          _SchoolInfoRow(
            icon: Icons.tag,
            label: 'School Code',
            value: school.schoolCode,
          ),
          _SchoolInfoRow(
            icon: Icons.email_outlined,
            label: 'School Email',
            value: school.email,
          ),
          _SchoolInfoRow(
            icon: Icons.phone_outlined,
            label: 'School Phone',
            value: school.phone,
          ),
          _SchoolInfoRow(
            icon: Icons.location_on_outlined,
            label: 'School Address',
            value: school.address,
          ),
          _SchoolInfoRow(
            icon: Icons.person_outline,
            label: 'Principal Name',
            value: school.principalName,
          ),
          _SchoolInfoRow(
            icon: Icons.language_outlined,
            label: 'Website',
            value: school.website,
          ),
          _SchoolInfoRow(
            icon: Icons.admin_panel_settings_outlined,
            label: 'Admin Name',
            value: school.adminName,
          ),
          _SchoolInfoRow(
            icon: Icons.alternate_email,
            label: 'Admin Email',
            value: school.adminEmail,
          ),
          _SchoolInfoRow(
            icon: Icons.phone_android_outlined,
            label: 'Admin Phone',
            value: school.adminPhone,
          ),
          _SchoolInfoRow(
            icon: Icons.verified_outlined,
            label: 'School Status',
            value: school.status.toUpperCase(),
            valueColor: school.status.toLowerCase() == 'active'
                ? Colors.green
                : Colors.orange,
          ),
        ],
      ),
    );
  }
}

class _SchoolInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _SchoolInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              size: 21,
              color: AppTheme.accent,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  SelectableText(
                    value.isEmpty ? 'Not available' : value,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: valueColor ?? AppTheme.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const Divider(height: 28),
      ],
    );
  }
}

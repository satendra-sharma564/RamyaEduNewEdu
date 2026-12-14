import 'package:flutter/material.dart';
import 'package:ramyaedu_app/core/theme/app_theme.dart';

import 'profile_card_widget.dart';

class AccountInformationWidget extends StatelessWidget {
  final String name;
  final String email;
  final String role;
  final String userId;
  final bool emailVerified;

  const AccountInformationWidget({
    super.key,
    required this.name,
    required this.email,
    required this.role,
    required this.userId,
    required this.emailVerified,
  });

  @override
  Widget build(BuildContext context) {
    return ProfileCardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Account Information',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 20),
          _AccountInfoRow(
            icon: Icons.person_outline,
            label: 'Account Name',
            value: name,
          ),
          _AccountInfoRow(
            icon: Icons.email_outlined,
            label: 'Email Address',
            value: email,
          ),
          _AccountInfoRow(
            icon: Icons.verified_user_outlined,
            label: 'Email Verification',
            value: emailVerified ? 'Verified' : 'Not Verified',
            valueColor: emailVerified ? Colors.green : Colors.orange,
          ),
          _AccountInfoRow(
            icon: Icons.admin_panel_settings_outlined,
            label: 'Account Role',
            value: role.replaceAll('_', ' ').toUpperCase(),
          ),
          _AccountInfoRow(
            icon: Icons.fingerprint,
            label: 'User ID',
            value: userId,
          ),
        ],
      ),
    );
  }
}

class _AccountInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _AccountInfoRow({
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

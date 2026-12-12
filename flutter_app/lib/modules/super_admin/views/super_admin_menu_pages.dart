import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class SuperAdminMenuPage extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;

  const SuperAdminMenuPage({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
  });

  static const Map<int, Map<String, dynamic>> pages = {
    1: {
      'title': 'School Management',
      'description':
          'Manage school registrations, details and school accounts.',
      'icon': Icons.apartment_outlined,
    },
    2: {
      'title': 'Subscription Management',
      'description': 'Manage subscription plans, renewals and entitlements.',
      'icon': Icons.subscriptions_outlined,
    },
    3: {
      'title': 'License Management',
      'description': 'Monitor and manage school licenses and activations.',
      'icon': Icons.verified_user_outlined,
    },
    4: {
      'title': 'Payment Management',
      'description': 'Review payments, transactions and payment records.',
      'icon': Icons.payments_outlined,
    },
    5: {
      'title': 'Reports & Analytics',
      'description': 'View platform reports and performance analytics.',
      'icon': Icons.analytics_outlined,
    },
    6: {
      'title': 'Support Tickets',
      'description': 'Manage school support requests and ticket status.',
      'icon': Icons.support_agent_outlined,
    },
    7: {
      'title': 'Platform Settings',
      'description':
          'Configure platform preferences and administration settings.',
      'icon': Icons.settings_outlined,
    },
    8: {
      'title': 'Admin Profile',
      'description': 'View and manage your Super Admin profile.',
      'icon': Icons.person_outline,
    },
  };

  factory SuperAdminMenuPage.fromIndex(int index) {
    final page = pages[index]!;

    return SuperAdminMenuPage(
      title: page['title'] as String,
      description: page['description'] as String,
      icon: page['icon'] as IconData,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.background,
      width: double.infinity,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 28),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    Icon(
                      icon,
                      size: 52,
                      color: AppTheme.accent,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'This section is ready for its management features.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/modules/school_admin/controllers/school_branding_controller.dart';
import 'package:ramyaedu_app/modules/school_admin/views/widgets/school_branding_section.dart';

class SchoolBrandingPage extends StatelessWidget {
  const SchoolBrandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final brandingController = Get.isRegistered<SchoolBrandingController>()
        ? Get.find<SchoolBrandingController>()
        : Get.put(SchoolBrandingController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'School Branding',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Manage your school logo and banner stored securely in Google Drive.',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 24),
              SchoolBrandingSection(controller: brandingController),
            ],
          ),
        ),
      ),
    );
  }
}

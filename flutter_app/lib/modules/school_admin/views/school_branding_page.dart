import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/school_admin/controllers/school_branding_controller.dart';
import 'package:ramyaedu_app/modules/school_admin/views/widgets/school_branding_section.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';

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
          constraints: const BoxConstraints(maxWidth: 940),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ErpPageHeader(
                title: 'School Branding',
                subtitle:
                    'Manage your school logo and banner stored securely in Google Drive.',
                icon: Icons.palette_rounded,
              ),
              const SizedBox(height: 22),
              SchoolBrandingSection(controller: brandingController),
            ],
          ),
        ),
      ),
    );
  }
}

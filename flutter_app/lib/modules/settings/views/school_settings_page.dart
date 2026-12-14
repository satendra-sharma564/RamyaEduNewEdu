import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/school_settings_controller.dart';

class SchoolSettingsPage extends StatelessWidget {
  const SchoolSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<SchoolSettingsController>()
        ? Get.find<SchoolSettingsController>()
        : Get.put(SchoolSettingsController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ErpPageHeader(
                title: 'School Settings',
                subtitle: 'Academic year, timings, receipts, and school configuration.',
                icon: Icons.settings_outlined,
                onRefresh: controller.fetchSettings,
              ),
              const SizedBox(height: 22),
              Obx(() {
                if (controller.errorMessage.value.isNotEmpty) {
                  return ErpErrorBanner(
                    message: controller.errorMessage.value,
                    onRetry: controller.fetchSettings,
                  );
                }
                return const SizedBox.shrink();
              }),
              Obx(() {
                if (controller.isLoading.value &&
                    controller.schoolName.value.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  );
                }

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: controller.formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (controller.schoolName.value.isNotEmpty) ...[
                            Text(
                              '${controller.schoolName.value} (${controller.schoolCode.value})',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                          Wrap(
                            spacing: 16,
                            runSpacing: 16,
                            children: [
                              _field(controller.academicYearCtrl,
                                  'Academic Year', required: true),
                              _field(controller.timingCtrl, 'School Timing',
                                  required: true),
                              SizedBox(
                                width: 260,
                                child: DropdownButtonFormField<String>(
                                  value: controller.attendanceMode.value,
                                  decoration: const InputDecoration(
                                      labelText: 'Attendance Mode'),
                                  items: const [
                                    DropdownMenuItem(
                                        value: 'Daily', child: Text('Daily')),
                                    DropdownMenuItem(
                                        value: 'Period-Wise',
                                        child: Text('Period-Wise')),
                                  ],
                                  onChanged: (v) {
                                    if (v != null) {
                                      controller.attendanceMode.value = v;
                                    }
                                  },
                                ),
                              ),
                              _field(controller.currencyCtrl, 'Currency Symbol',
                                  required: true),
                              _field(controller.receiptPrefixCtrl,
                                  'Receipt Prefix', required: true),
                              _field(controller.principalCtrl,
                                  'Principal Name'),
                              _field(controller.phoneCtrl, 'Contact Phone'),
                              _field(controller.websiteCtrl, 'School Website'),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: controller.addressCtrl,
                            maxLines: 2,
                            decoration: const InputDecoration(
                                labelText: 'School Address'),
                          ),
                          const SizedBox(height: 22),
                          Align(
                            alignment: Alignment.centerRight,
                            child: ElevatedButton.icon(
                              onPressed: controller.isSaving.value
                                  ? null
                                  : controller.saveSettings,
                              icon: controller.isSaving.value
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.save_outlined),
                              label: Text(
                                controller.isSaving.value
                                    ? 'Saving...'
                                    : 'Save Settings',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String label, {
    bool required = false,
  }) {
    return SizedBox(
      width: 260,
      child: TextFormField(
        controller: ctrl,
        decoration: InputDecoration(labelText: label),
        validator: required
            ? (v) =>
                (v == null || v.trim().isEmpty) ? '$label is required' : null
            : null,
      ),
    );
  }
}

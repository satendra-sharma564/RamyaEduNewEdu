import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/super_admin/controllers/platform_settings_controller.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';

class PlatformSettingsPage extends StatelessWidget {
  const PlatformSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<PlatformSettingsController>()
        ? Get.find<PlatformSettingsController>()
        : Get.put(PlatformSettingsController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'Platform Settings',
            subtitle:
                'Configure platform support contacts, default trial/grace policy, and onboarding controls.',
            icon: Icons.settings_outlined,
            onRefresh: controller.fetchSettings,
          ),
          const SizedBox(height: 18),
          Obx(() {
            if (controller.errorMessage.value.isNotEmpty) {
              return ErpErrorBanner(
                message: controller.errorMessage.value,
                onRetry: controller.fetchSettings,
              );
            }
            if (controller.isLoading.value) {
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
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          controller: controller.platformNameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Platform Name *',
                          ),
                          validator: (v) =>
                              (v == null || v.trim().length < 2)
                                  ? 'Required'
                                  : null,
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: controller.supportEmailCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Support Email *',
                                ),
                                validator: (v) =>
                                    (v == null || !v.contains('@'))
                                        ? 'Enter valid email'
                                        : null,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: TextFormField(
                                controller: controller.supportPhoneCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Support Phone *',
                                ),
                                validator: (v) =>
                                    (v == null || v.trim().length < 7)
                                        ? 'Required'
                                        : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: controller.currencyCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Default Currency *',
                                ),
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                        ? 'Required'
                                        : null,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: TextFormField(
                                controller: controller.trialDaysCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Default Trial Days *',
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: TextFormField(
                                controller: controller.graceDaysCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Read-Only Grace Days (Default 15) *',
                                  helperText:
                                      'Days after expiry before automatic full portal block',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Allow New School Registrations'),
                          subtitle: const Text(
                            'Enable onboarding new school accounts from Super Admin.',
                          ),
                          value: controller.allowNewRegistrations.value,
                          onChanged: (v) =>
                              controller.allowNewRegistrations.value = v,
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Maintenance Mode'),
                          subtitle: const Text(
                            'Flag platform-wide scheduled maintenance state.',
                          ),
                          value: controller.maintenanceMode.value,
                          onChanged: (v) =>
                              controller.maintenanceMode.value = v,
                        ),
                        const SizedBox(height: 18),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton.icon(
                            onPressed: controller.isSaving.value
                                ? null
                                : controller.saveSettings,
                            icon: const Icon(Icons.save_outlined),
                            label: Text(
                              controller.isSaving.value
                                  ? 'Saving...'
                                  : 'Save Platform Settings',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

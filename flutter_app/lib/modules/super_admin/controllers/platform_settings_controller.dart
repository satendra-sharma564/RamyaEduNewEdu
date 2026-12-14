import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/super_admin/models/platform_settings_model.dart';
import 'package:ramyaedu_app/modules/super_admin/services/super_admin_repository.dart';

class PlatformSettingsController extends GetxController {
  PlatformSettingsController({
    SuperAdminRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  SuperAdminRepository? _repository;
  final bool autoFetch;

  SuperAdminRepository get repository =>
      _repository ??= SuperAdminRepository();

  final formKey = GlobalKey<FormState>();
  final platformNameCtrl = TextEditingController(text: 'RamyaEdu');
  final supportEmailCtrl = TextEditingController(text: 'support@ramyaedu.com');
  final supportPhoneCtrl = TextEditingController(text: '+91-9000000000');
  final currencyCtrl = TextEditingController(text: 'INR');
  final trialDaysCtrl = TextEditingController(text: '14');
  final graceDaysCtrl = TextEditingController(text: '14');

  final RxBool maintenanceMode = false.obs;
  final RxBool allowNewRegistrations = true.obs;
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchSettings();
  }

  Future<void> fetchSettings() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final s = await repository.runGuarded<PlatformSettingsModel>(
        (auth) => repository.api.getPlatformSettings(auth),
        (data) => PlatformSettingsModel.fromJson(
          Map<String, dynamic>.from((data['settings'] as Map?) ?? {}),
        ),
        'Unable to load platform settings.',
      );
      platformNameCtrl.text = s.platformName;
      supportEmailCtrl.text = s.supportEmail;
      supportPhoneCtrl.text = s.supportPhone;
      currencyCtrl.text = s.defaultCurrency;
      trialDaysCtrl.text = s.defaultTrialDays.toString();
      graceDaysCtrl.text = s.defaultGraceDays.toString();
      maintenanceMode.value = s.maintenanceMode;
      allowNewRegistrations.value = s.allowNewRegistrations;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> saveSettings() async {
    if (isSaving.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;
    try {
      isSaving.value = true;
      await repository.runGuarded<void>(
        (auth) => repository.api.savePlatformSettings(auth, {
          'platformName': platformNameCtrl.text.trim(),
          'supportEmail': supportEmailCtrl.text.trim(),
          'supportPhone': supportPhoneCtrl.text.trim(),
          'defaultCurrency': currencyCtrl.text.trim().toUpperCase(),
          'defaultTrialDays': int.tryParse(trialDaysCtrl.text.trim()) ?? 14,
          'defaultGraceDays': int.tryParse(graceDaysCtrl.text.trim()) ?? 14,
          'maintenanceMode': maintenanceMode.value,
          'allowNewRegistrations': allowNewRegistrations.value,
        }),
        (_) {},
        'Unable to save platform settings.',
      );
      Get.snackbar(
        'Saved',
        'Platform settings updated cleanly.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Save Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    platformNameCtrl.dispose();
    supportEmailCtrl.dispose();
    supportPhoneCtrl.dispose();
    currencyCtrl.dispose();
    trialDaysCtrl.dispose();
    graceDaysCtrl.dispose();
    super.onClose();
  }
}

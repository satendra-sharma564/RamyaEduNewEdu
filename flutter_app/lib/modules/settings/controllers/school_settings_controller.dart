import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/services/api/school_admin_repository.dart';
import '../models/school_settings_model.dart';

class SchoolSettingsController extends GetxController {
  SchoolSettingsController({
    SchoolAdminRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  SchoolAdminRepository? _repository;
  final bool autoFetch;

  SchoolAdminRepository get repository =>
      _repository ??= SchoolAdminRepository();

  final formKey = GlobalKey<FormState>();
  final academicYearCtrl = TextEditingController(text: '2026-2027');
  final timingCtrl = TextEditingController(text: '08:00 AM - 02:00 PM');
  final currencyCtrl = TextEditingController(text: '₹');
  final receiptPrefixCtrl = TextEditingController(text: 'RCPT-');
  final principalCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final websiteCtrl = TextEditingController();

  final RxString attendanceMode = 'Daily'.obs;
  final RxString schoolName = ''.obs;
  final RxString schoolCode = ''.obs;
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) {
      fetchSettings();
    }
  }

  Future<void> fetchSettings() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final model = await repository.runGuarded<SchoolSettingsModel>(
        (auth) => repository.api.getSchoolSettings(auth),
        (data) => SchoolSettingsModel.fromJson(
          Map<String, dynamic>.from((data['settings'] as Map?) ?? {}),
        ),
        'Unable to load school settings.',
      );

      schoolName.value = model.schoolName;
      schoolCode.value = model.schoolCode;
      principalCtrl.text = model.principalName;
      phoneCtrl.text = model.phone;
      addressCtrl.text = model.address;
      websiteCtrl.text = model.website;
      academicYearCtrl.text = model.academicYear;
      timingCtrl.text = model.schoolTiming;
      attendanceMode.value = model.attendanceMode == 'Period-Wise'
          ? 'Period-Wise'
          : 'Daily';
      currencyCtrl.text = model.currencySymbol;
      receiptPrefixCtrl.text = model.receiptPrefix;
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
        (auth) => repository.api.updateSchoolSettings(auth, {
          'academicYear': academicYearCtrl.text.trim(),
          'schoolTiming': timingCtrl.text.trim(),
          'attendanceMode': attendanceMode.value,
          'currencySymbol': currencyCtrl.text.trim(),
          'receiptPrefix': receiptPrefixCtrl.text.trim(),
          'principalName': principalCtrl.text.trim(),
          if (phoneCtrl.text.trim().isNotEmpty) 'phone': phoneCtrl.text.trim(),
          if (addressCtrl.text.trim().isNotEmpty)
            'address': addressCtrl.text.trim(),
          'website': websiteCtrl.text.trim(),
        }),
        (_) {},
        'Unable to save settings.',
      );
      Get.snackbar(
        'Saved',
        'School settings updated cleanly.',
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
    academicYearCtrl.dispose();
    timingCtrl.dispose();
    currencyCtrl.dispose();
    receiptPrefixCtrl.dispose();
    principalCtrl.dispose();
    phoneCtrl.dispose();
    addressCtrl.dispose();
    websiteCtrl.dispose();
    super.onClose();
  }
}

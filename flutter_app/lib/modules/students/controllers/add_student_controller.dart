import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/classes/controllers/classes_controller.dart';
import 'package:ramyaedu_app/modules/classes/models/school_class_model.dart';
import 'package:ramyaedu_app/services/api/school_admin_repository.dart';
import '../models/student_model.dart';
import 'student_controller.dart';

class AddStudentController extends GetxController {
  final StudentModel? student;
  final bool autoFetchClasses;
  final SchoolAdminRepository? _repository;

  AddStudentController({
    this.student,
    this.autoFetchClasses = true,
    SchoolAdminRepository? repository,
  }) : _repository = repository;

  static const String customOptionToken = '__custom__';

  static const List<String> defaultClasses = [
    'Nursery',
    'LKG',
    'UKG',
    'Class 1',
    'Class 2',
    'Class 3',
    'Class 4',
    'Class 5',
    'Class 6',
    'Class 7',
    'Class 8',
    'Class 9',
    'Class 10',
    'Class 11',
    'Class 12',
  ];

  static const List<String> defaultSections = ['A', 'B', 'C', 'D', 'E'];

  final formKey = GlobalKey<FormState>();

  final name = TextEditingController();
  final admissionNo = TextEditingController();
  final dob = TextEditingController();
  final fatherName = TextEditingController();
  final motherName = TextEditingController();
  final phone = TextEditingController();
  final email = TextEditingController();
  final address = TextEditingController();
  final city = TextEditingController();
  final pinCode = TextEditingController();
  final customClassCtrl = TextEditingController();
  final customSectionCtrl = TextEditingController();

  final gender = ''.obs;
  final className = ''.obs;
  final section = ''.obs;
  final isCustomClass = false.obs;
  final isCustomSection = false.obs;
  final isLoadingClasses = false.obs;
  final isSaving = false.obs;

  final RxList<SchoolClassModel> configuredClasses = <SchoolClassModel>[].obs;

  PlatformFile? selectedPhotoFile;
  PlatformFile? selectedCertificateFile;

  Uint8List? photoBytes;
  Uint8List? birthCertificateBytes;

  String birthCertificateName = '';
  String birthCertificateExtension = '';

  List<String> get availableClasses {
    final result = <String>[];
    final seen = <String>{};

    void addUnique(String value) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return;
      final key = trimmed.toLowerCase();
      if (seen.add(key)) {
        result.add(trimmed);
      }
    }

    for (final c in configuredClasses) {
      addUnique(c.className);
    }
    for (final c in defaultClasses) {
      addUnique(c);
    }
    if (!isCustomClass.value && className.value.trim().isNotEmpty) {
      addUnique(className.value);
    }
    return result;
  }

  List<String> get availableSections {
    final result = <String>[];
    final seen = <String>{};

    void addUnique(String value) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return;
      final key = trimmed.toLowerCase();
      if (seen.add(key)) {
        result.add(trimmed);
      }
    }

    final activeClass = effectiveClassName.toLowerCase();
    for (final c in configuredClasses) {
      if (activeClass.isEmpty ||
          c.className.trim().toLowerCase() == activeClass) {
        addUnique(c.section);
      }
    }
    for (final s in defaultSections) {
      addUnique(s);
    }
    if (!isCustomSection.value && section.value.trim().isNotEmpty) {
      addUnique(section.value);
    }
    return result;
  }

  String get effectiveClassName => isCustomClass.value
      ? customClassCtrl.text.trim()
      : className.value.trim();

  String get effectiveSection => isCustomSection.value
      ? customSectionCtrl.text.trim()
      : section.value.trim();

  @override
  void onInit() {
    super.onInit();

    if (Get.isRegistered<ClassesController>()) {
      configuredClasses.assignAll(Get.find<ClassesController>().items);
    }

    final s = student;
    if (s != null) {
      name.text = s.name;
      admissionNo.text = s.admissionNo;
      dob.text = s.dob;
      fatherName.text = s.fatherName;
      motherName.text = s.motherName;
      phone.text = s.phone;
      email.text = s.email;
      address.text = s.address;
      city.text = s.city;
      pinCode.text = s.pinCode;

      gender.value = s.gender;
      className.value = s.className;
      section.value = s.section;

      final inPresetClasses = availableClasses.any(
        (c) => c.toLowerCase() == s.className.trim().toLowerCase(),
      );
      if (!inPresetClasses && s.className.trim().isNotEmpty) {
        isCustomClass.value = true;
        customClassCtrl.text = s.className.trim();
      }

      final inPresetSections = availableSections.any(
        (sec) => sec.toLowerCase() == s.section.trim().toLowerCase(),
      );
      if (!inPresetSections && s.section.trim().isNotEmpty) {
        isCustomSection.value = true;
        customSectionCtrl.text = s.section.trim();
      }

      photoBytes = s.photoBytes;
      birthCertificateBytes = s.birthCertificateBytes;
      birthCertificateName = s.birthCertificateName;
      birthCertificateExtension = s.birthCertificateExtension;
    }

    if (autoFetchClasses && configuredClasses.isEmpty) {
      loadSchoolClasses();
    }
  }

  Future<void> loadSchoolClasses() async {
    try {
      isLoadingClasses.value = true;
      final repo = _repository ?? SchoolAdminRepository();
      final list = await repo.runGuarded<List<SchoolClassModel>>(
        (auth) => repo.api.getClasses(auth),
        (data) => ((data['classes'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => SchoolClassModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        'Unable to load school classes.',
      );
      configuredClasses.assignAll(list);
      if (Get.isRegistered<ClassesController>()) {
        Get.find<ClassesController>().items.assignAll(list);
      }
    } catch (_) {
      // Keep default classes + custom entry working seamlessly if offline
    } finally {
      isLoadingClasses.value = false;
    }
  }

  void selectClass(String? value) {
    if (value == null) {
      className.value = '';
      return;
    }
    if (value == customOptionToken) {
      enableCustomClass();
      return;
    }
    isCustomClass.value = false;
    className.value = value;
  }

  void enableCustomClass() {
    if (className.value.trim().isNotEmpty &&
        customClassCtrl.text.trim().isEmpty) {
      customClassCtrl.text = className.value.trim();
    }
    isCustomClass.value = true;
  }

  void useClassDropdown() {
    final typed = customClassCtrl.text.trim();
    if (typed.isNotEmpty) {
      final matched = availableClasses.firstWhereOrNull(
        (c) => c.toLowerCase() == typed.toLowerCase(),
      );
      className.value = matched ?? typed;
    }
    isCustomClass.value = false;
  }

  void selectSection(String? value) {
    if (value == null) {
      section.value = '';
      return;
    }
    if (value == customOptionToken) {
      enableCustomSection();
      return;
    }
    isCustomSection.value = false;
    section.value = value;
  }

  void enableCustomSection() {
    if (section.value.trim().isNotEmpty &&
        customSectionCtrl.text.trim().isEmpty) {
      customSectionCtrl.text = section.value.trim();
    }
    isCustomSection.value = true;
  }

  void useSectionDropdown() {
    final typed = customSectionCtrl.text.trim();
    if (typed.isNotEmpty) {
      final matched = availableSections.firstWhereOrNull(
        (s) => s.toLowerCase() == typed.toLowerCase(),
      );
      section.value = matched ?? typed;
    }
    isCustomSection.value = false;
  }

  void setStudentPhoto(PlatformFile? file) {
    selectedPhotoFile = file;
    photoBytes = file?.bytes;
  }

  void setBirthCertificate(PlatformFile? file) {
    selectedCertificateFile = file;
    birthCertificateBytes = file?.bytes;
    birthCertificateName = file?.name ?? '';
    birthCertificateExtension = file?.extension?.toLowerCase() ?? '';
  }

  Future<void> selectDob(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(2015),
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
    );

    if (date != null) {
      dob.text = '${date.day}/${date.month}/${date.year}';
    }
  }

  String? validateDob(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Date of birth is required';
    }
    return null;
  }

  Future<void> saveStudent() async {
    if (isSaving.value) return;

    FocusManager.instance.primaryFocus?.unfocus();

    if (!formKey.currentState!.validate()) {
      Get.snackbar(
        'Validation Error',
        'Please complete all required fields correctly.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final studentController = Get.find<StudentController>();
    final admission = admissionNo.text.trim().toLowerCase();

    final isDuplicate = studentController.students.any((s) {
      return s.admissionNo.trim().toLowerCase() == admission &&
          s.id != student?.id;
    });

    if (isDuplicate) {
      Get.snackbar(
        'Duplicate Admission Number',
        'This Admission Number is already registered.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final draft = StudentModel(
      id: student?.id ?? '',
      name: name.text.trim(),
      admissionNo: admissionNo.text.trim(),
      className: effectiveClassName,
      section: effectiveSection,
      phone: phone.text.trim(),
      status: student?.status ?? 'Active',
      dob: dob.text.trim(),
      gender: gender.value,
      fatherName: fatherName.text.trim(),
      motherName: motherName.text.trim(),
      email: email.text.trim(),
      address: address.text.trim(),
      city: city.text.trim(),
      pinCode: pinCode.text.trim(),
      photoFileId: student?.photoFileId ?? '',
      photoMimeType: student?.photoMimeType ?? '',
      birthCertificateFileId: student?.birthCertificateFileId ?? '',
      birthCertificateMimeType: student?.birthCertificateMimeType ?? '',
      photoBytes: photoBytes,
      birthCertificateBytes: birthCertificateBytes,
      birthCertificateName: birthCertificateName,
      birthCertificateExtension: birthCertificateExtension,
    );

    try {
      isSaving.value = true;
      await studentController.saveStudentRecord(
        draft,
        isEdit: student != null,
        photoFile: selectedPhotoFile,
        certificateFile: selectedCertificateFile,
      );

      Get.back();

      Future.delayed(const Duration(milliseconds: 250), () {
        Get.snackbar(
          'Success',
          student == null
              ? 'Student added successfully!'
              : 'Student updated successfully!',
          snackPosition: SnackPosition.BOTTOM,
        );
      });
    } catch (error) {
      Get.snackbar(
        'Save Failed',
        error.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    name.dispose();
    admissionNo.dispose();
    dob.dispose();
    fatherName.dispose();
    motherName.dispose();
    phone.dispose();
    email.dispose();
    address.dispose();
    city.dispose();
    pinCode.dispose();
    customClassCtrl.dispose();
    customSectionCtrl.dispose();
    super.onClose();
  }
}

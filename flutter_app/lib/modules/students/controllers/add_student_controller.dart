// import 'dart:typed_data';
// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// import '../models/student_model.dart';
// import 'student_controller.dart';

// class AddStudentController extends GetxController {
//   final formKey = GlobalKey<FormState>();

//   final name = TextEditingController();
//   final admissionNo = TextEditingController();
//   final dob = TextEditingController();
//   final fatherName = TextEditingController();
//   final motherName = TextEditingController();
//   final phone = TextEditingController();
//   final email = TextEditingController();
//   final address = TextEditingController();
//   final city = TextEditingController();
//   final pinCode = TextEditingController();

//   final gender = ''.obs;
//   final className = ''.obs;
//   final section = ''.obs;

//   final classes = List.generate(12, (i) => 'Class ${i + 1}');
//   final sections = ['A', 'B', 'C', 'D'];

//   Uint8List? photoBytes;
//   Uint8List? birthCertificateBytes;

//   String birthCertificateName = '';
//   String birthCertificateExtension = '';

//   void setStudentPhoto(PlatformFile? file) {
//     photoBytes = file?.bytes;
//   }

//   void setBirthCertificate(PlatformFile? file) {
//     birthCertificateBytes = file?.bytes;
//     birthCertificateName = file?.name ?? '';
//     birthCertificateExtension = file?.extension?.toLowerCase() ?? '';
//   }

//   Future<void> selectDob(BuildContext context) async {
//     final date = await showDatePicker(
//       context: context,
//       initialDate: DateTime(2015),
//       firstDate: DateTime(1990),
//       lastDate: DateTime.now(),
//     );

//     if (date != null) {
//       dob.text = '${date.day}/${date.month}/${date.year}';
//     }
//   }

//   String? validateDob(String? value) {
//     if (value == null || value.trim().isEmpty) {
//       return 'Date of birth is required';
//     }
//     return null;
//   }

//   void saveStudent() {
//     FocusManager.instance.primaryFocus?.unfocus();

//     if (!formKey.currentState!.validate()) {
//       Get.snackbar(
//         'Validation Error',
//         'Please complete all required fields correctly.',
//         snackPosition: SnackPosition.BOTTOM,
//       );
//       return;
//     }

//     final student = StudentModel(
//       id: DateTime.now().millisecondsSinceEpoch.toString(),
//       name: name.text.trim(),
//       admissionNo: admissionNo.text.trim(),
//       className: className.value,
//       section: section.value,
//       phone: phone.text.trim(),
//       status: 'Active',
//       dob: dob.text.trim(),
//       gender: gender.value,
//       fatherName: fatherName.text.trim(),
//       motherName: motherName.text.trim(),
//       email: email.text.trim(),
//       address: address.text.trim(),
//       city: city.text.trim(),
//       pinCode: pinCode.text.trim(),
//       photoBytes: photoBytes,
//       birthCertificateBytes: birthCertificateBytes,
//       birthCertificateName: birthCertificateName,
//       birthCertificateExtension: birthCertificateExtension,
//     );

//     Get.find<StudentController>().addStudent(student);

//     Get.back();

//     Future.delayed(const Duration(milliseconds: 300), () {
//       Get.snackbar(
//         'Success',
//         'Student added successfully!',
//         snackPosition: SnackPosition.BOTTOM,
//       );
//     });
//   }

//   @override
//   void onClose() {
//     name.dispose();
//     admissionNo.dispose();
//     dob.dispose();
//     fatherName.dispose();
//     motherName.dispose();
//     phone.dispose();
//     email.dispose();
//     address.dispose();
//     city.dispose();
//     pinCode.dispose();
//     super.onClose();
//   }
// }

import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/student_model.dart';
import 'student_controller.dart';

class AddStudentController extends GetxController {
  final StudentModel? student;

  AddStudentController({this.student});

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

  final gender = ''.obs;
  final className = ''.obs;
  final section = ''.obs;

  final classes = List.generate(12, (i) => 'Class ${i + 1}');
  final sections = ['A', 'B', 'C', 'D'];

  Uint8List? photoBytes;
  Uint8List? birthCertificateBytes;

  String birthCertificateName = '';
  String birthCertificateExtension = '';

  @override
  void onInit() {
    super.onInit();

    final s = student;
    if (s == null) return;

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

    photoBytes = s.photoBytes;
    birthCertificateBytes = s.birthCertificateBytes;
    birthCertificateName = s.birthCertificateName;
    birthCertificateExtension = s.birthCertificateExtension;
  }

  void setStudentPhoto(PlatformFile? file) {
    photoBytes = file?.bytes;
  }

  void setBirthCertificate(PlatformFile? file) {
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

  void saveStudent() {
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

    final updatedStudent = StudentModel(
      id: student?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: name.text.trim(),
      admissionNo: admissionNo.text.trim(),
      className: className.value,
      section: section.value,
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
      photoBytes: photoBytes,
      birthCertificateBytes: birthCertificateBytes,
      birthCertificateName: birthCertificateName,
      birthCertificateExtension: birthCertificateExtension,
    );

    if (student == null) {
      studentController.addStudent(updatedStudent);
    } else {
      studentController.updateStudent(updatedStudent);
    }

    Get.back();

    Future.delayed(const Duration(milliseconds: 300), () {
      Get.snackbar(
        'Success',
        student == null
            ? 'Student added successfully!'
            : 'Student updated successfully!',
        snackPosition: SnackPosition.BOTTOM,
      );
    });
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
    super.onClose();
  }
}

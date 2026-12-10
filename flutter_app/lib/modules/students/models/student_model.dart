import 'dart:typed_data';

class StudentModel {
  final String id;
  final String name;
  final String admissionNo;
  final String className;
  final String section;
  final String phone;
  final String status;
  final String dob;
  final String gender;
  final String fatherName;
  final String motherName;
  final String email;
  final String address;
  final String city;
  final String pinCode;
  final Uint8List? photoBytes;
  final Uint8List? birthCertificateBytes;
  final String birthCertificateName;
  final String birthCertificateExtension;

  const StudentModel({
    required this.id,
    required this.name,
    required this.admissionNo,
    required this.className,
    required this.section,
    required this.phone,
    required this.status,
    this.dob = '',
    this.gender = '',
    this.fatherName = '',
    this.motherName = '',
    this.email = '',
    this.address = '',
    this.city = '',
    this.pinCode = '',
    this.photoBytes,
    this.birthCertificateBytes,
    this.birthCertificateName = '',
    this.birthCertificateExtension = '',
  });
}

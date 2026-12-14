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
  final String photoFileId;
  final String photoMimeType;
  final String birthCertificateFileId;
  final String birthCertificateMimeType;
  final Uint8List? photoBytes;
  final Uint8List? birthCertificateBytes;
  final String birthCertificateName;
  final String birthCertificateExtension;
  final bool hasLogin;
  final String authUid;
  final bool hasParentLogin;
  final String parentAuthUid;
  final String parentLoginEmail;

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
    this.photoFileId = '',
    this.photoMimeType = '',
    this.birthCertificateFileId = '',
    this.birthCertificateMimeType = '',
    this.photoBytes,
    this.birthCertificateBytes,
    this.birthCertificateName = '',
    this.birthCertificateExtension = '',
    this.hasLogin = false,
    this.authUid = '',
    this.hasParentLogin = false,
    this.parentAuthUid = '',
    this.parentLoginEmail = '',
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      admissionNo: json['admissionNo']?.toString() ?? '',
      className: json['className']?.toString() ?? '',
      section: json['section']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Active',
      dob: json['dob']?.toString() ?? '',
      gender: json['gender']?.toString() ?? '',
      fatherName: json['fatherName']?.toString() ?? '',
      motherName: json['motherName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      pinCode: json['pinCode']?.toString() ?? '',
      photoFileId: json['photoFileId']?.toString() ?? '',
      photoMimeType: json['photoMimeType']?.toString() ?? '',
      birthCertificateFileId: json['birthCertificateFileId']?.toString() ?? '',
      birthCertificateName: json['birthCertificateName']?.toString() ?? '',
      birthCertificateExtension:
          json['birthCertificateExtension']?.toString() ?? '',
      birthCertificateMimeType:
          json['birthCertificateMimeType']?.toString() ?? '',
      hasLogin: json['hasLogin'] == true ||
          (json['authUid']?.toString().isNotEmpty ?? false),
      authUid: json['authUid']?.toString() ?? '',
      hasParentLogin: json['hasParentLogin'] == true ||
          (json['parentAuthUid']?.toString().isNotEmpty ?? false),
      parentAuthUid: json['parentAuthUid']?.toString() ?? '',
      parentLoginEmail: json['parentLoginEmail']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toApiPayload() {
    return {
      'name': name,
      'admissionNo': admissionNo,
      'className': className,
      'section': section,
      'phone': phone,
      'status': status,
      'dob': dob,
      'gender': gender,
      'fatherName': fatherName,
      'motherName': motherName,
      'email': email,
      'address': address,
      'city': city,
      'pinCode': pinCode,
    };
  }

  StudentModel copyWith({
    String? id,
    String? name,
    String? admissionNo,
    String? className,
    String? section,
    String? phone,
    String? status,
    String? dob,
    String? gender,
    String? fatherName,
    String? motherName,
    String? email,
    String? address,
    String? city,
    String? pinCode,
    String? photoFileId,
    String? photoMimeType,
    String? birthCertificateFileId,
    String? birthCertificateMimeType,
    Uint8List? photoBytes,
    Uint8List? birthCertificateBytes,
    String? birthCertificateName,
    String? birthCertificateExtension,
    bool? hasLogin,
    String? authUid,
    bool? hasParentLogin,
    String? parentAuthUid,
    String? parentLoginEmail,
    bool clearPhotoBytes = false,
    bool clearCertificateBytes = false,
  }) {
    return StudentModel(
      id: id ?? this.id,
      name: name ?? this.name,
      admissionNo: admissionNo ?? this.admissionNo,
      className: className ?? this.className,
      section: section ?? this.section,
      phone: phone ?? this.phone,
      status: status ?? this.status,
      dob: dob ?? this.dob,
      gender: gender ?? this.gender,
      fatherName: fatherName ?? this.fatherName,
      motherName: motherName ?? this.motherName,
      email: email ?? this.email,
      address: address ?? this.address,
      city: city ?? this.city,
      pinCode: pinCode ?? this.pinCode,
      photoFileId: photoFileId ?? this.photoFileId,
      photoMimeType: photoMimeType ?? this.photoMimeType,
      birthCertificateFileId:
          birthCertificateFileId ?? this.birthCertificateFileId,
      birthCertificateMimeType:
          birthCertificateMimeType ?? this.birthCertificateMimeType,
      photoBytes: clearPhotoBytes ? null : (photoBytes ?? this.photoBytes),
      birthCertificateBytes: clearCertificateBytes
          ? null
          : (birthCertificateBytes ?? this.birthCertificateBytes),
      birthCertificateName: birthCertificateName ?? this.birthCertificateName,
      birthCertificateExtension:
          birthCertificateExtension ?? this.birthCertificateExtension,
      hasLogin: hasLogin ?? this.hasLogin,
      authUid: authUid ?? this.authUid,
      hasParentLogin: hasParentLogin ?? this.hasParentLogin,
      parentAuthUid: parentAuthUid ?? this.parentAuthUid,
      parentLoginEmail: parentLoginEmail ?? this.parentLoginEmail,
    );
  }
}

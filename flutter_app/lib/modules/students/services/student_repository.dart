import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http_parser/http_parser.dart';

import 'package:ramyaedu_app/core/network/dio_client.dart';
import 'package:ramyaedu_app/modules/auth/services/firebase_auth_service.dart';
import 'package:ramyaedu_app/services/api/students_api_service.dart';
import '../models/student_model.dart';

class StudentRepository {
  StudentRepository({
    Dio? dio,
    FirebaseAuthService? authService,
  })  : _dio = dio ?? DioClient.instance,
        _authService = authService;

  final Dio _dio;
  final FirebaseAuthService? _authService;
  late final StudentsApiService _api = StudentsApiService(_dio);

  Future<String> _authHeader() async {
    final auth = _authService ?? FirebaseAuthService();
    final token = await auth.getIdToken(forceRefresh: true);
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found.');
    }
    return 'Bearer $token';
  }

  String _extractError(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }
    return e.message ?? fallback;
  }

  Future<List<StudentModel>> fetchStudents({
    String? search,
    String? status,
  }) async {
    try {
      final data = await _api.getStudents(
        await _authHeader(),
        search: search,
        status: status,
      );
      if (data is! Map || data['success'] != true || data['students'] is! List) {
        throw Exception(
          data is Map
              ? data['message']?.toString() ?? 'Unable to load students.'
              : 'Invalid server response.',
        );
      }
      return (data['students'] as List)
          .whereType<Map>()
          .map((e) => StudentModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Unable to load students.'));
    }
  }

  Future<StudentModel> createStudent(StudentModel student) async {
    try {
      final data = await _api.createStudent(
        await _authHeader(),
        student.toApiPayload(),
      );
      if (data is! Map || data['success'] != true || data['student'] is! Map) {
        throw Exception(
          data is Map
              ? data['message']?.toString() ?? 'Unable to add student.'
              : 'Invalid server response.',
        );
      }
      return StudentModel.fromJson(
        Map<String, dynamic>.from(data['student'] as Map),
      );
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Unable to add student.'));
    }
  }

  Future<StudentModel> updateStudent(StudentModel student) async {
    try {
      final data = await _api.updateStudent(
        await _authHeader(),
        student.id,
        student.toApiPayload(),
      );
      if (data is! Map || data['success'] != true || data['student'] is! Map) {
        throw Exception(
          data is Map
              ? data['message']?.toString() ?? 'Unable to update student.'
              : 'Invalid server response.',
        );
      }
      return StudentModel.fromJson(
        Map<String, dynamic>.from(data['student'] as Map),
      );
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Unable to update student.'));
    }
  }

  Future<void> deleteStudent(String studentId) async {
    try {
      final data = await _api.deleteStudent(
        await _authHeader(),
        studentId,
      );
      if (data is! Map || data['success'] != true) {
        throw Exception(
          data is Map
              ? data['message']?.toString() ?? 'Unable to delete student.'
              : 'Invalid server response.',
        );
      }
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Unable to delete student.'));
    }
  }

  Future<StudentModel> uploadDocument({
    required String studentId,
    required String docType,
    required PlatformFile file,
  }) async {
    final bytes = file.bytes;
    if (bytes == null || bytes.isEmpty) {
      throw Exception('Selected file could not be read.');
    }
    final ext = file.extension?.toLowerCase() ?? '';
    final mimeType = switch (ext) {
      'pdf' => 'application/pdf',
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };

    try {
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          bytes,
          filename: file.name,
          contentType: MediaType.parse(mimeType),
        ),
      });

      final response = await _dio.post(
        '/api/students/$studentId/documents/$docType',
        data: formData,
        options: Options(headers: {'Authorization': await _authHeader()}),
      );
      final data = response.data;
      if (data is! Map || data['success'] != true || data['student'] is! Map) {
        throw Exception(
          data is Map
              ? data['message']?.toString() ?? 'Document upload failed.'
              : 'Invalid server response.',
        );
      }
      return StudentModel.fromJson(
        Map<String, dynamic>.from(data['student'] as Map),
      );
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Document upload failed.'));
    }
  }

  Future<Uint8List> fetchDocumentBytes({
    required String studentId,
    required String docType,
  }) async {
    try {
      final response = await _dio.get<List<int>>(
        '/api/students/$studentId/documents/$docType',
        options: Options(
          responseType: ResponseType.bytes,
          headers: {'Authorization': await _authHeader()},
        ),
      );
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) {
        throw Exception('Document file is empty.');
      }
      return Uint8List.fromList(bytes);
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Unable to download document.'));
    }
  }

  Future<StudentModel> provisionLogin({
    required String studentId,
    required String email,
    required String password,
  }) async {
    try {
      final data = await _api.provisionStudentLogin(
        await _authHeader(),
        studentId,
        {
          'email': email,
          'password': password,
        },
      );
      if (data is! Map || data['success'] != true || data['student'] is! Map) {
        throw Exception(
          data is Map
              ? data['message']?.toString() ?? 'Unable to create student login.'
              : 'Invalid server response.',
        );
      }
      return StudentModel.fromJson(
        Map<String, dynamic>.from(data['student'] as Map),
      );
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Unable to create student login.'));
    }
  }

  Future<StudentModel> provisionParentLogin({
    required String studentId,
    required String parentName,
    required String email,
    required String password,
  }) async {
    try {
      final data = await _api.provisionParentLogin(
        await _authHeader(),
        studentId,
        {
          'parentName': parentName,
          'email': email,
          'password': password,
        },
      );
      if (data is! Map || data['success'] != true || data['student'] is! Map) {
        throw Exception(
          data is Map
              ? data['message']?.toString() ?? 'Unable to create parent login.'
              : 'Invalid server response.',
        );
      }
      return StudentModel.fromJson(
        Map<String, dynamic>.from(data['student'] as Map),
      );
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Unable to create parent login.'));
    }
  }
}

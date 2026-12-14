import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http_parser/http_parser.dart';

import 'package:ramyaedu_app/core/network/dio_client.dart';
import 'package:ramyaedu_app/modules/auth/services/firebase_auth_service.dart';
import 'package:ramyaedu_app/services/api/google_drive_api_service.dart';
import '../models/google_drive_models.dart';

class GoogleDriveRepository {
  GoogleDriveRepository({
    Dio? dio,
    FirebaseAuthService? authService,
  })  : _dio = dio ?? DioClient.instance,
        _authService = authService;

  final Dio _dio;
  final FirebaseAuthService? _authService;
  late final GoogleDriveApiService _api = GoogleDriveApiService(_dio);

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

  Future<GoogleDriveStatusModel> getStatus() async {
    try {
      final data = await _api.getStatus(await _authHeader());
      if (data is! Map || data['success'] != true) {
        throw Exception('Unable to fetch Google Drive status.');
      }
      return GoogleDriveStatusModel.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Unable to fetch Google Drive status.'));
    }
  }

  Future<String> getConnectUrl() async {
    try {
      final data = await _api.getConnectUrl(await _authHeader());
      if (data is! Map ||
          data['success'] != true ||
          data['authorizationUrl'] == null) {
        throw Exception('Unable to generate Google OAuth link.');
      }
      return data['authorizationUrl'].toString();
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Unable to start Google Drive OAuth.'));
    }
  }

  Future<String> disconnect() async {
    try {
      final data = await _api.disconnect(await _authHeader());
      if (data is! Map || data['success'] != true) {
        throw Exception('Unable to disconnect Google Drive.');
      }
      return data['message']?.toString() ?? 'Google Drive disconnected.';
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Unable to disconnect Google Drive.'));
    }
  }

  Future<List<SchoolDocumentItem>> getDocuments() async {
    try {
      final data = await _api.getDocuments(await _authHeader());
      if (data is! Map ||
          data['success'] != true ||
          data['documents'] is! List) {
        throw Exception('Unable to load school documents.');
      }
      return (data['documents'] as List)
          .whereType<Map>()
          .map((e) => SchoolDocumentItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Unable to load school documents.'));
    }
  }

  Future<void> uploadDocument(PlatformFile file) async {
    final bytes = file.bytes;
    if (bytes == null || bytes.isEmpty) {
      throw Exception('Unable to read selected document.');
    }

    final ext = file.extension?.toLowerCase() ?? '';
    final mimeType = switch (ext) {
      'pdf' => 'application/pdf',
      'doc' => 'application/msword',
      'docx' =>
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      'xls' => 'application/vnd.ms-excel',
      'xlsx' =>
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      'ppt' => 'application/vnd.ms-powerpoint',
      'pptx' =>
        'application/vnd.openxmlformats-officedocument.presentationml.presentation',
      'csv' => 'text/csv',
      'txt' => 'text/plain',
      _ => throw Exception(
          'Allowed formats: PDF, DOC, DOCX, XLS, XLSX, PPT, PPTX, TXT, CSV.',
        ),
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
        '/api/google-drive/documents',
        data: formData,
        options: Options(headers: {'Authorization': await _authHeader()}),
      );
      final data = response.data;
      if (data is! Map || data['success'] != true) {
        throw Exception(
          data is Map
              ? data['message']?.toString() ?? 'Document upload failed.'
              : 'Invalid server response.',
        );
      }
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Document upload failed.'));
    }
  }

  Future<Uint8List> downloadDocumentBytes(String documentId) async {
    try {
      final response = await _dio.get<List<int>>(
        '/api/google-drive/documents/$documentId/download',
        options: Options(
          responseType: ResponseType.bytes,
          headers: {'Authorization': await _authHeader()},
        ),
      );
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) {
        throw Exception('Document data is empty.');
      }
      return Uint8List.fromList(bytes);
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Unable to download document.'));
    }
  }

  Future<void> deleteDocument(String documentId) async {
    try {
      final data = await _api.deleteDocument(await _authHeader(), documentId);
      if (data is! Map || data['success'] != true) {
        throw Exception('Unable to delete document.');
      }
    } on DioException catch (e) {
      throw Exception(_extractError(e, 'Unable to delete document.'));
    }
  }
}

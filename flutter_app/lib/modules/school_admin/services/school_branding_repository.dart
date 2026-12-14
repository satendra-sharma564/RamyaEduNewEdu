import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http_parser/http_parser.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../services/api/branding_api_service.dart';
import 'package:ramyaedu_app/modules/auth/services/firebase_auth_service.dart';

import '../models/school_branding_model.dart';

class SchoolBrandingRepository {
  final Dio _dio = DioClient.instance;
  late final BrandingApiService _brandingApi = BrandingApiService(_dio);
  final FirebaseAuthService _authService = FirebaseAuthService();

  Future<String> _getAuthorizationHeader() async {
    final token = await _authService.getIdToken(
      forceRefresh: true,
    );

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found.');
    }

    return 'Bearer $token';
  }

  String _errorMessage(DioException error) {
    final data = error.response?.data;

    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }

    return error.message ?? 'Something went wrong.';
  }

  Future<SchoolBrandingModel> getBranding() async {
    try {
      final data = await _brandingApi.getBranding(
        await _getAuthorizationHeader(),
      );

      if (data is! Map || data['success'] != true || data['assets'] is! Map) {
        throw Exception(
          data is Map
              ? data['message']?.toString() ??
                  'Unable to load branding details.'
              : 'Invalid server response.',
        );
      }

      return SchoolBrandingModel.fromJson(
        Map<String, dynamic>.from(data['assets'] as Map),
      );
    } on DioException catch (error) {
      throw Exception(_errorMessage(error));
    }
  }

  Future<void> uploadBranding({
    required String assetType,
    required PlatformFile file,
  }) async {
    if (assetType != 'logo' && assetType != 'banner') {
      throw Exception('Invalid branding asset type.');
    }

    final bytes = file.bytes;

    if (bytes == null || bytes.isEmpty) {
      throw Exception('Unable to read selected image.');
    }

    final extension = file.extension?.toLowerCase();

    final mimeType = switch (extension) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => throw Exception('Only JPG, PNG and WEBP are allowed.'),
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
        '/api/google-drive/branding/$assetType',
        data: formData,
        options: Options(
          headers: {
            'Authorization': await _getAuthorizationHeader(),
          },
        ),
      );

      final data = response.data;

      if (data is! Map || data['success'] != true) {
        throw Exception(
          data is Map
              ? data['message']?.toString() ?? 'Image upload failed.'
              : 'Invalid server response.',
        );
      }
    } on DioException catch (error) {
      throw Exception(_errorMessage(error));
    }
  }

  Future<Uint8List> getBrandingImage({
    required String assetType,
    required String fileId,
  }) async {
    try {
      final response = await _dio.get<List<int>>(
        '/api/google-drive/assets/$assetType/$fileId',
        options: Options(
          responseType: ResponseType.bytes,
          headers: {
            'Authorization': await _getAuthorizationHeader(),
          },
        ),
      );

      final bytes = response.data;

      if (bytes == null || bytes.isEmpty) {
        throw Exception('Image data is empty.');
      }

      return Uint8List.fromList(bytes);
    } on DioException catch (error) {
      throw Exception(_errorMessage(error));
    }
  }
}

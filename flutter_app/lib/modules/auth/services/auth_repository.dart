import 'package:dio/dio.dart';

import '../../../core/network/dio_client.dart';
import '../../../services/api/auth_api_service.dart';
import '../models/auth_me_response.dart';
import 'firebase_auth_service.dart';

class AuthRepository {
  final FirebaseAuthService _firebaseAuthService = FirebaseAuthService();

  late final AuthApiService _authApiService =
      AuthApiService(DioClient.instance);

  Future<AuthMeResponse> getCurrentUser() async {
    final token = await _firebaseAuthService.getIdToken(
      forceRefresh: true,
    );

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found.');
    }

    try {
      final response = await _authApiService.getCurrentUser(
        'Bearer $token',
      );

      if (!response.success) {
        throw Exception(response.message);
      }

      return response;
    } on DioException catch (e) {
      final message = e.response?.data is Map
          ? e.response?.data['message']?.toString()
          : null;

      if (message != null && message.isNotEmpty) {
        throw Exception(message);
      }

      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw Exception(
          'Backend server is waking up (timeout). Please wait a few seconds and tap Retry.',
        );
      }

      if (e.type == DioExceptionType.connectionError) {
        throw Exception(
          'Cannot connect to backend server (${DioClient.resolvedBaseUrl}). Please check your internet and tap Retry.',
        );
      }

      throw Exception('Unable to verify user with backend.');
    }
  }
}

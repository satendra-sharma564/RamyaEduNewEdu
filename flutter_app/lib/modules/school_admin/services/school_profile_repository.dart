import 'package:dio/dio.dart';
import 'package:ramyaedu_app/modules/auth/services/firebase_auth_service.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../services/api/schools_api_service.dart';
//import '../../../auth/services/firebase_auth_service.dart';
import '../models/school_profile_model.dart';

class SchoolProfileRepository {
  final FirebaseAuthService _firebaseAuthService = FirebaseAuthService();

  late final SchoolsApiService _schoolsApiService =
      SchoolsApiService(DioClient.instance);

  Future<SchoolProfileModel> getMySchool() async {
    try {
      final token = await _firebaseAuthService.getIdToken(
        forceRefresh: true,
      );

      if (token == null || token.isEmpty) {
        throw Exception('Authentication token not found.');
      }

      final response = await _schoolsApiService.getMySchool(
        'Bearer $token',
      );

      if (response is! Map ||
          response['success'] != true ||
          response['school'] is! Map) {
        throw Exception(
          response is Map
              ? response['message']?.toString() ??
                  'Unable to load school details.'
              : 'Invalid server response.',
        );
      }

      return SchoolProfileModel.fromJson(
        Map<String, dynamic>.from(response['school'] as Map),
      );
    } on DioException catch (error) {
      final data = error.response?.data;

      final message = data is Map && data['message'] != null
          ? data['message'].toString()
          : 'Unable to load school details.';

      throw Exception(message);
    }
  }
}

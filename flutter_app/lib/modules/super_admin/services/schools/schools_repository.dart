import 'package:dio/dio.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../services/api/schools_api_service.dart';
import '../../../auth/services/firebase_auth_service.dart';
import '../../models/schools/school_model.dart';

class SchoolsRepository {
  final FirebaseAuthService _firebaseAuthService = FirebaseAuthService();

  late final SchoolsApiService _schoolsApiService =
      SchoolsApiService(DioClient.instance);

  Future<String> _getAuthorizationHeader() async {
    final token = await _firebaseAuthService.getIdToken(
      forceRefresh: true,
    );

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found.');
    }

    return 'Bearer $token';
  }

  String _getErrorMessage(
    DioException error,
    String fallback,
  ) {
    final data = error.response?.data;

    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }

    return fallback;
  }

  Future<List<SchoolModel>> getSchools() async {
    try {
      final authorization = await _getAuthorizationHeader();

      final response = await _schoolsApiService.getSchools(
        authorization,
      );

      if (response is! Map ||
          response['success'] != true ||
          response['schools'] is! List) {
        throw Exception('Invalid schools response from server.');
      }

      final schoolList = response['schools'] as List;

      return schoolList.map((item) {
        return SchoolModel.fromJson(
          Map<String, dynamic>.from(item as Map),
        );
      }).toList();
    } on DioException catch (error) {
      throw Exception(
        _getErrorMessage(
          error,
          'Unable to fetch schools.',
        ),
      );
    }
  }

  Future<SchoolModel> getMySchool() async {
    try {
      final authorization = await _getAuthorizationHeader();

      final response = await _schoolsApiService.getMySchool(
        authorization,
      );

      if (response is! Map ||
          response['success'] != true ||
          response['school'] is! Map) {
        throw Exception(
          response is Map
              ? response['message']?.toString() ??
                  'Invalid school response from server.'
              : 'Invalid response from server.',
        );
      }

      return SchoolModel.fromJson(
        Map<String, dynamic>.from(response['school'] as Map),
      );
    } on DioException catch (error) {
      throw Exception(
        _getErrorMessage(
          error,
          'Unable to fetch your school details.',
        ),
      );
    }
  }

  Future<Map<String, dynamic>> createSchool(
    Map<String, dynamic> schoolData,
  ) async {
    try {
      final authorization = await _getAuthorizationHeader();

      final response = await _schoolsApiService.createSchool(
        authorization,
        schoolData,
      );

      if (response is! Map || response['success'] != true) {
        throw Exception(
          response is Map
              ? response['message']?.toString() ?? 'Unable to create school.'
              : 'Invalid response from server.',
        );
      }

      return Map<String, dynamic>.from(response);
    } on DioException catch (error) {
      throw Exception(
        _getErrorMessage(
          error,
          'Unable to create school.',
        ),
      );
    }
  }

  Future<SchoolModel> updateSchoolStatus(
    String id,
    String status,
  ) async {
    try {
      final authorization = await _getAuthorizationHeader();

      final response = await _schoolsApiService.updateSchoolStatus(
        authorization,
        id,
        {'status': status},
      );

      if (response is! Map ||
          response['success'] != true ||
          response['school'] is! Map) {
        throw Exception('Invalid response from server.');
      }

      return SchoolModel.fromJson(
        Map<String, dynamic>.from(response['school'] as Map),
      );
    } on DioException catch (error) {
      throw Exception(
        _getErrorMessage(
          error,
          'Unable to update school status.',
        ),
      );
    }
  }
}

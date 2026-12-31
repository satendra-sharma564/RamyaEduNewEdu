import 'package:dio/dio.dart';

import 'package:ramyaedu_app/core/network/dio_client.dart';
import 'package:ramyaedu_app/modules/auth/services/firebase_auth_service.dart';
import 'package:ramyaedu_app/services/api/super_admin_api_service.dart';

class SuperAdminRepository {
  SuperAdminRepository({
    Dio? dio,
    FirebaseAuthService? authService,
  })  : _dio = dio ?? DioClient.instance,
        _authService = authService;

  final Dio _dio;
  final FirebaseAuthService? _authService;
  late final SuperAdminApiService api = SuperAdminApiService(_dio);

  Future<String> authHeader() async {
    final auth = _authService ?? FirebaseAuthService();
    final token = await auth.getIdToken(forceRefresh: true);
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found.');
    }
    return 'Bearer $token';
  }

  Future<T> runGuarded<T>(
    Future<dynamic> Function(String auth) call,
    T Function(Map<String, dynamic> data) parse,
    String fallbackError,
  ) async {
    try {
      final res = await call(await authHeader());
      if (res is! Map) {
        throw Exception('Invalid server response.');
      }
      final map = Map<String, dynamic>.from(res);
      if (map['success'] != true) {
        throw Exception(map['message']?.toString() ?? fallbackError);
      }
      return parse(map);
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map && data['message'] != null) {
        throw Exception(data['message'].toString());
      }
      throw Exception(e.message ?? fallbackError);
    }
  }

  Future<Map<String, dynamic>> putSubscription(
    String id,
    Map<String, dynamic> payload,
  ) async {
    try {
      final header = await authHeader();
      final res = await _dio.put<dynamic>(
        '/api/super-admin/subscriptions/$id',
        data: payload,
        options: Options(headers: {'Authorization': header}),
      );
      if (res.data is! Map) {
        throw Exception('Invalid server response.');
      }
      final map = Map<String, dynamic>.from(res.data as Map);
      if (map['success'] != true) {
        throw Exception(
          map['message']?.toString() ?? 'Unable to update subscription.',
        );
      }
      return Map<String, dynamic>.from((map['subscription'] as Map?) ?? {});
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map && data['message'] != null) {
        throw Exception(data['message'].toString());
      }
      throw Exception(e.message ?? 'Unable to update subscription.');
    }
  }

  Future<Map<String, dynamic>> renewSubscription(
    String id,
    Map<String, dynamic> payload,
  ) async {
    try {
      final header = await authHeader();
      final res = await _dio.post<dynamic>(
        '/api/super-admin/subscriptions/$id/renew',
        data: payload,
        options: Options(headers: {'Authorization': header}),
      );
      if (res.data is! Map) {
        throw Exception('Invalid server response.');
      }
      final map = Map<String, dynamic>.from(res.data as Map);
      if (map['success'] != true) {
        throw Exception(
          map['message']?.toString() ?? 'Unable to renew subscription.',
        );
      }
      return Map<String, dynamic>.from((map['subscription'] as Map?) ?? {});
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map && data['message'] != null) {
        throw Exception(data['message'].toString());
      }
      throw Exception(e.message ?? 'Unable to renew subscription.');
    }
  }
}

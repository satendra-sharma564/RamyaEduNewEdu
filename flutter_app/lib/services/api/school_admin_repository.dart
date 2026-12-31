import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'package:ramyaedu_app/core/network/dio_client.dart';
import 'package:ramyaedu_app/modules/attendance/models/attendance_sheet_model.dart';
import 'package:ramyaedu_app/modules/auth/services/firebase_auth_service.dart';
import 'school_admin_api_service.dart';

class SchoolAdminRepository {
  SchoolAdminRepository({
    Dio? dio,
    FirebaseAuthService? authService,
  })  : _dio = dio ?? DioClient.instance,
        _authService = authService;

  final Dio _dio;
  final FirebaseAuthService? _authService;
  late final SchoolAdminApiService api = SchoolAdminApiService(_dio);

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

  Future<List<AttendanceSheetModel>> getAttendanceSheets({
    String? date,
    String? startDate,
    String? endDate,
    String? className,
    String? section,
  }) async {
    final params = <String, dynamic>{
      if (date != null && date.isNotEmpty) 'date': date,
      if (startDate != null && startDate.isNotEmpty) 'startDate': startDate,
      if (endDate != null && endDate.isNotEmpty) 'endDate': endDate,
      if (className != null && className.isNotEmpty && className != 'All')
        'className': className,
      if (section != null && section.isNotEmpty && section != 'All')
        'section': section,
    };

    try {
      final header = await authHeader();
      final res = await _dio.get<dynamic>(
        '/api/operations/attendance',
        queryParameters: params,
        options: Options(headers: {'Authorization': header}),
      );
      if (res.data is! Map) {
        throw Exception('Invalid attendance response.');
      }
      final map = Map<String, dynamic>.from(res.data as Map);
      if (map['success'] != true) {
        throw Exception(
          map['message']?.toString() ?? 'Unable to load attendance.',
        );
      }
      return ((map['sheets'] as List?) ?? const [])
          .whereType<Map>()
          .map(
            (e) => AttendanceSheetModel.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList();
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map && data['message'] != null) {
        throw Exception(data['message'].toString());
      }
      throw Exception(e.message ?? 'Unable to load attendance.');
    }
  }

  Future<Uint8List> downloadAttendanceReportBytes({
    String? date,
    String? startDate,
    String? endDate,
    String? className,
    String? section,
  }) async {
    final params = <String, dynamic>{
      if (date != null && date.isNotEmpty) 'date': date,
      if (startDate != null && startDate.isNotEmpty) 'startDate': startDate,
      if (endDate != null && endDate.isNotEmpty) 'endDate': endDate,
      if (className != null && className.isNotEmpty && className != 'All')
        'className': className,
      if (section != null && section.isNotEmpty && section != 'All')
        'section': section,
    };

    try {
      final header = await authHeader();
      final res = await _dio.get<List<int>>(
        '/api/operations/attendance/report',
        queryParameters: params,
        options: Options(
          responseType: ResponseType.bytes,
          headers: {'Authorization': header},
        ),
      );
      final bytes = res.data;
      if (bytes == null || bytes.isEmpty) {
        throw Exception('Empty attendance report received.');
      }
      return Uint8List.fromList(bytes);
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Unable to download attendance report.');
    }
  }
}

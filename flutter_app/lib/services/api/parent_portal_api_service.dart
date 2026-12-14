import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'parent_portal_api_service.g.dart';

@RestApi(baseUrl: 'http://localhost:5000')
abstract class ParentPortalApiService {
  factory ParentPortalApiService(
    Dio dio, {
    String? baseUrl,
  }) = _ParentPortalApiService;

  @GET('/api/parent-portal/dashboard')
  Future<dynamic> getDashboard(
    @Header('Authorization') String authorization, {
    @Query('studentId') String? studentId,
  });

  @GET('/api/parent-portal/attendance')
  Future<dynamic> getAttendance(
    @Header('Authorization') String authorization, {
    @Query('studentId') String? studentId,
  });

  @GET('/api/parent-portal/fees')
  Future<dynamic> getFees(
    @Header('Authorization') String authorization, {
    @Query('studentId') String? studentId,
  });

  @GET('/api/parent-portal/results')
  Future<dynamic> getResults(
    @Header('Authorization') String authorization, {
    @Query('studentId') String? studentId,
  });

  @GET('/api/parent-portal/notices')
  Future<dynamic> getNoticesAndUpdates(
    @Header('Authorization') String authorization, {
    @Query('studentId') String? studentId,
  });
}

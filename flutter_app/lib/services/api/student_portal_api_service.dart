import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'student_portal_api_service.g.dart';

@RestApi(baseUrl: 'http://localhost:5000')
abstract class StudentPortalApiService {
  factory StudentPortalApiService(
    Dio dio, {
    String? baseUrl,
  }) = _StudentPortalApiService;

  @GET('/api/student-portal/dashboard')
  Future<dynamic> getDashboard(
    @Header('Authorization') String authorization,
  );

  @GET('/api/student-portal/attendance')
  Future<dynamic> getAttendance(
    @Header('Authorization') String authorization,
  );

  @GET('/api/student-portal/fees')
  Future<dynamic> getFees(
    @Header('Authorization') String authorization,
  );

  @GET('/api/student-portal/results')
  Future<dynamic> getResults(
    @Header('Authorization') String authorization,
  );

  @GET('/api/student-portal/timetable')
  Future<dynamic> getTimetable(
    @Header('Authorization') String authorization,
  );

  @GET('/api/student-portal/notices')
  Future<dynamic> getNotices(
    @Header('Authorization') String authorization,
  );
}

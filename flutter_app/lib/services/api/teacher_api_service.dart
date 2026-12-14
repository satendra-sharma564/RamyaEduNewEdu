import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'teacher_api_service.g.dart';

@RestApi(baseUrl: 'http://localhost:5000')
abstract class TeacherApiService {
  factory TeacherApiService(
    Dio dio, {
    String? baseUrl,
  }) = _TeacherApiService;

  @GET('/api/teacher/dashboard')
  Future<dynamic> getDashboard(
    @Header('Authorization') String authorization, {
    @Query('date') String? date,
  });

  @GET('/api/teacher/classes')
  Future<dynamic> getClassesAndStudents(
    @Header('Authorization') String authorization,
  );

  @GET('/api/teacher/attendance')
  Future<dynamic> getAttendance(
    @Header('Authorization') String authorization, {
    @Query('date') String? date,
  });

  @POST('/api/teacher/attendance/mark')
  Future<dynamic> markAttendance(
    @Header('Authorization') String authorization,
    @Body() Map<String, dynamic> body,
  );

  @GET('/api/teacher/examinations')
  Future<dynamic> getExaminations(
    @Header('Authorization') String authorization,
  );

  @POST('/api/teacher/examinations/{id}/results')
  Future<dynamic> saveExamResults(
    @Header('Authorization') String authorization,
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @GET('/api/teacher/timetable')
  Future<dynamic> getTimetable(
    @Header('Authorization') String authorization,
  );

  @GET('/api/teacher/notices')
  Future<dynamic> getNotices(
    @Header('Authorization') String authorization,
  );
}

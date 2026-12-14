import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'students_api_service.g.dart';

@RestApi(baseUrl: 'http://localhost:5000')
abstract class StudentsApiService {
  factory StudentsApiService(
    Dio dio, {
    String? baseUrl,
  }) = _StudentsApiService;

  @GET('/api/students')
  Future<dynamic> getStudents(
    @Header('Authorization') String authorization, {
    @Query('search') String? search,
    @Query('status') String? status,
  });

  @POST('/api/students')
  Future<dynamic> createStudent(
    @Header('Authorization') String authorization,
    @Body() Map<String, dynamic> body,
  );

  @PUT('/api/students/{studentId}')
  Future<dynamic> updateStudent(
    @Header('Authorization') String authorization,
    @Path('studentId') String studentId,
    @Body() Map<String, dynamic> body,
  );

  @POST('/api/students/{studentId}/provision-login')
  Future<dynamic> provisionStudentLogin(
    @Header('Authorization') String authorization,
    @Path('studentId') String studentId,
    @Body() Map<String, dynamic> body,
  );

  @POST('/api/students/{studentId}/provision-parent-login')
  Future<dynamic> provisionParentLogin(
    @Header('Authorization') String authorization,
    @Path('studentId') String studentId,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/students/{studentId}')
  Future<dynamic> deleteStudent(
    @Header('Authorization') String authorization,
    @Path('studentId') String studentId,
  );
}

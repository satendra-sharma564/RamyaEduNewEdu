import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'schools_api_service.g.dart';

@RestApi(baseUrl: 'http://localhost:5000')
abstract class SchoolsApiService {
  factory SchoolsApiService(
    Dio dio, {
    String? baseUrl,
  }) = _SchoolsApiService;

  @GET('/api/schools')
  Future<dynamic> getSchools(
    @Header('Authorization') String authorization,
  );

  @POST('/api/schools')
  Future<dynamic> createSchool(
    @Header('Authorization') String authorization,
    @Body() Map<String, dynamic> body,
  );

  @PATCH('/api/schools/{id}/status')
  Future<dynamic> updateSchoolStatus(
    @Header('Authorization') String authorization,
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @GET('/api/schools/my-school')
  Future<dynamic> getMySchool(
    @Header('Authorization') String authorization,
  );
}

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'staff_portal_api_service.g.dart';

@RestApi(baseUrl: 'http://localhost:5000')
abstract class StaffPortalApiService {
  factory StaffPortalApiService(
    Dio dio, {
    String? baseUrl,
  }) = _StaffPortalApiService;

  @GET('/api/staff-portal/dashboard')
  Future<dynamic> getDashboard(
    @Header('Authorization') String authorization,
  );

  @GET('/api/staff-portal/transport')
  Future<dynamic> getTransportRoutes(
    @Header('Authorization') String authorization,
  );

  @PATCH('/api/staff-portal/transport/{id}/status')
  Future<dynamic> updateTransportStatus(
    @Header('Authorization') String authorization,
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @GET('/api/staff-portal/library')
  Future<dynamic> getLibraryBooks(
    @Header('Authorization') String authorization,
  );

  @POST('/api/staff-portal/library')
  Future<dynamic> createLibraryBook(
    @Header('Authorization') String authorization,
    @Body() Map<String, dynamic> body,
  );

  @PATCH('/api/staff-portal/library/{id}/circulation')
  Future<dynamic> updateLibraryCirculation(
    @Header('Authorization') String authorization,
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @GET('/api/staff-portal/fees')
  Future<dynamic> getFees(
    @Header('Authorization') String authorization,
  );

  @PATCH('/api/staff-portal/fees/{id}/pay')
  Future<dynamic> collectFeePayment(
    @Header('Authorization') String authorization,
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @GET('/api/staff-portal/notices')
  Future<dynamic> getNoticesAndDirectory(
    @Header('Authorization') String authorization,
  );
}

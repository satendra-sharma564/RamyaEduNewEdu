import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'super_admin_api_service.g.dart';

@RestApi(baseUrl: 'http://localhost:5000')
abstract class SuperAdminApiService {
  factory SuperAdminApiService(
    Dio dio, {
    String? baseUrl,
  }) = _SuperAdminApiService;

  @GET('/api/super-admin/dashboard')
  Future<dynamic> getDashboard(
    @Header('Authorization') String authorization,
  );

  @GET('/api/super-admin/subscriptions')
  Future<dynamic> getSubscriptions(
    @Header('Authorization') String authorization,
  );

  @POST('/api/super-admin/subscriptions')
  Future<dynamic> createSubscription(
    @Header('Authorization') String authorization,
    @Body() Map<String, dynamic> body,
  );

  @PATCH('/api/super-admin/subscriptions/{id}/status')
  Future<dynamic> updateSubscriptionStatus(
    @Header('Authorization') String authorization,
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/super-admin/subscriptions/{id}')
  Future<dynamic> deleteSubscription(
    @Header('Authorization') String authorization,
    @Path('id') String id,
  );

  @GET('/api/super-admin/licenses')
  Future<dynamic> getLicenses(
    @Header('Authorization') String authorization,
  );

  @POST('/api/super-admin/licenses')
  Future<dynamic> issueLicense(
    @Header('Authorization') String authorization,
    @Body() Map<String, dynamic> body,
  );

  @PATCH('/api/super-admin/licenses/{id}/status')
  Future<dynamic> updateLicenseStatus(
    @Header('Authorization') String authorization,
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/super-admin/licenses/{id}')
  Future<dynamic> deleteLicense(
    @Header('Authorization') String authorization,
    @Path('id') String id,
  );

  @GET('/api/super-admin/payments')
  Future<dynamic> getPayments(
    @Header('Authorization') String authorization,
  );

  @POST('/api/super-admin/payments')
  Future<dynamic> recordPayment(
    @Header('Authorization') String authorization,
    @Body() Map<String, dynamic> body,
  );

  @PATCH('/api/super-admin/payments/{id}/status')
  Future<dynamic> updatePaymentStatus(
    @Header('Authorization') String authorization,
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/super-admin/payments/{id}')
  Future<dynamic> deletePayment(
    @Header('Authorization') String authorization,
    @Path('id') String id,
  );

  @GET('/api/super-admin/analytics')
  Future<dynamic> getAnalytics(
    @Header('Authorization') String authorization,
  );

  @GET('/api/super-admin/tickets')
  Future<dynamic> getTickets(
    @Header('Authorization') String authorization,
  );

  @POST('/api/super-admin/tickets')
  Future<dynamic> createTicket(
    @Header('Authorization') String authorization,
    @Body() Map<String, dynamic> body,
  );

  @PATCH('/api/super-admin/tickets/{id}')
  Future<dynamic> updateTicket(
    @Header('Authorization') String authorization,
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/super-admin/tickets/{id}')
  Future<dynamic> deleteTicket(
    @Header('Authorization') String authorization,
    @Path('id') String id,
  );

  @GET('/api/super-admin/settings')
  Future<dynamic> getPlatformSettings(
    @Header('Authorization') String authorization,
  );

  @PUT('/api/super-admin/settings')
  Future<dynamic> savePlatformSettings(
    @Header('Authorization') String authorization,
    @Body() Map<String, dynamic> body,
  );
}

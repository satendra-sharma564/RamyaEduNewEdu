import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'branding_api_service.g.dart';

@RestApi(baseUrl: 'http://localhost:5000')
abstract class BrandingApiService {
  factory BrandingApiService(
    Dio dio, {
    String? baseUrl,
  }) = _BrandingApiService;

  @GET('/api/google-drive/branding')
  Future<dynamic> getBranding(
    @Header('Authorization') String authorization,
  );
}

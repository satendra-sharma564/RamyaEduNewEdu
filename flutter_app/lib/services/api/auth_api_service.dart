import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../../modules/auth/models/auth_me_response.dart';

part 'auth_api_service.g.dart';

@RestApi(baseUrl: 'http://localhost:5000')
abstract class AuthApiService {
  factory AuthApiService(
    Dio dio, {
    String? baseUrl,
  }) = _AuthApiService;

  @GET('/api/auth/me')
  Future<AuthMeResponse> getCurrentUser(
    @Header('Authorization') String authorization,
  );
}

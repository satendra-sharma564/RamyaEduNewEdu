import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'google_drive_api_service.g.dart';

@RestApi(baseUrl: 'http://localhost:5000')
abstract class GoogleDriveApiService {
  factory GoogleDriveApiService(
    Dio dio, {
    String? baseUrl,
  }) = _GoogleDriveApiService;

  @GET('/api/google-drive/connect')
  Future<dynamic> getConnectUrl(
    @Header('Authorization') String authorization,
  );

  @GET('/api/google-drive/status')
  Future<dynamic> getStatus(
    @Header('Authorization') String authorization,
  );

  @POST('/api/google-drive/disconnect')
  Future<dynamic> disconnect(
    @Header('Authorization') String authorization,
  );

  @GET('/api/google-drive/documents')
  Future<dynamic> getDocuments(
    @Header('Authorization') String authorization,
  );

  @DELETE('/api/google-drive/documents/{documentId}')
  Future<dynamic> deleteDocument(
    @Header('Authorization') String authorization,
    @Path('documentId') String documentId,
  );
}

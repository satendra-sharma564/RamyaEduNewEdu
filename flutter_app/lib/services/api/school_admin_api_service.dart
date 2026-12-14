import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'school_admin_api_service.g.dart';

@RestApi(baseUrl: 'http://localhost:5000')
abstract class SchoolAdminApiService {
  factory SchoolAdminApiService(
    Dio dio, {
    String? baseUrl,
  }) = _SchoolAdminApiService;

  @GET('/api/school-admin/overview')
  Future<dynamic> getDashboardOverview(
    @Header('Authorization') String authorization, {
    @Query('date') String? date,
  });

  @GET('/api/school-admin/settings')
  Future<dynamic> getSchoolSettings(
    @Header('Authorization') String authorization,
  );

  @PUT('/api/school-admin/settings')
  Future<dynamic> updateSchoolSettings(
    @Header('Authorization') String authorization,
    @Body() Map<String, dynamic> body,
  );

  // Staff / Teachers
  @GET('/api/academics/staff')
  Future<dynamic> getStaff(@Header('Authorization') String authorization);

  @POST('/api/academics/staff')
  Future<dynamic> createStaff(
    @Header('Authorization') String authorization,
    @Body() Map<String, dynamic> body,
  );

  @PUT('/api/academics/staff/{id}')
  Future<dynamic> updateStaff(
    @Header('Authorization') String authorization,
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/academics/staff/{id}')
  Future<dynamic> deleteStaff(
    @Header('Authorization') String authorization,
    @Path('id') String id,
  );

  @POST('/api/academics/staff/{id}/provision-login')
  Future<dynamic> provisionStaffLogin(
    @Header('Authorization') String authorization,
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  // Classes & Subjects
  @GET('/api/academics/classes')
  Future<dynamic> getClasses(@Header('Authorization') String authorization);

  @POST('/api/academics/classes')
  Future<dynamic> createClass(
    @Header('Authorization') String authorization,
    @Body() Map<String, dynamic> body,
  );

  @PUT('/api/academics/classes/{id}')
  Future<dynamic> updateClass(
    @Header('Authorization') String authorization,
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/academics/classes/{id}')
  Future<dynamic> deleteClass(
    @Header('Authorization') String authorization,
    @Path('id') String id,
  );

  // Timetable
  @GET('/api/academics/timetable')
  Future<dynamic> getTimetable(@Header('Authorization') String authorization);

  @POST('/api/academics/timetable')
  Future<dynamic> saveTimetableSlot(
    @Header('Authorization') String authorization,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/academics/timetable/{id}')
  Future<dynamic> deleteTimetableSlot(
    @Header('Authorization') String authorization,
    @Path('id') String id,
  );

  // Attendance
  @GET('/api/operations/attendance')
  Future<dynamic> getAttendance(
    @Header('Authorization') String authorization, {
    @Query('date') String? date,
  });

  @POST('/api/operations/attendance/mark')
  Future<dynamic> markAttendance(
    @Header('Authorization') String authorization,
    @Body() Map<String, dynamic> body,
  );

  // Fees & Payments
  @GET('/api/operations/fees')
  Future<dynamic> getFees(@Header('Authorization') String authorization);

  @POST('/api/operations/fees')
  Future<dynamic> createFee(
    @Header('Authorization') String authorization,
    @Body() Map<String, dynamic> body,
  );

  @PATCH('/api/operations/fees/{id}/pay')
  Future<dynamic> collectFeePayment(
    @Header('Authorization') String authorization,
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/operations/fees/{id}')
  Future<dynamic> deleteFee(
    @Header('Authorization') String authorization,
    @Path('id') String id,
  );

  // Examinations & Results
  @GET('/api/operations/examinations')
  Future<dynamic> getExaminations(
      @Header('Authorization') String authorization);

  @POST('/api/operations/examinations')
  Future<dynamic> createExamination(
    @Header('Authorization') String authorization,
    @Body() Map<String, dynamic> body,
  );

  @POST('/api/operations/examinations/{id}/results')
  Future<dynamic> saveExamResults(
    @Header('Authorization') String authorization,
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/operations/examinations/{id}')
  Future<dynamic> deleteExamination(
    @Header('Authorization') String authorization,
    @Path('id') String id,
  );

  // Transport
  @GET('/api/campus/transport')
  Future<dynamic> getTransportRoutes(
      @Header('Authorization') String authorization);

  @POST('/api/campus/transport')
  Future<dynamic> createTransportRoute(
    @Header('Authorization') String authorization,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/campus/transport/{id}')
  Future<dynamic> deleteTransportRoute(
    @Header('Authorization') String authorization,
    @Path('id') String id,
  );

  // Library
  @GET('/api/campus/library')
  Future<dynamic> getLibraryBooks(
      @Header('Authorization') String authorization);

  @POST('/api/campus/library')
  Future<dynamic> createLibraryBook(
    @Header('Authorization') String authorization,
    @Body() Map<String, dynamic> body,
  );

  @PATCH('/api/campus/library/{id}/circulation')
  Future<dynamic> circulateLibraryBook(
    @Header('Authorization') String authorization,
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/campus/library/{id}')
  Future<dynamic> deleteLibraryBook(
    @Header('Authorization') String authorization,
    @Path('id') String id,
  );

  // Notice Board
  @GET('/api/campus/notices')
  Future<dynamic> getNotices(@Header('Authorization') String authorization);

  @POST('/api/campus/notices')
  Future<dynamic> createNotice(
    @Header('Authorization') String authorization,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/campus/notices/{id}')
  Future<dynamic> deleteNotice(
    @Header('Authorization') String authorization,
    @Path('id') String id,
  );

  // Communication
  @GET('/api/campus/communications')
  Future<dynamic> getCommunications(
      @Header('Authorization') String authorization);

  @POST('/api/campus/communications')
  Future<dynamic> sendCommunication(
    @Header('Authorization') String authorization,
    @Body() Map<String, dynamic> body,
  );
}

import 'package:get/get.dart';

import 'package:ramyaedu_app/services/api/school_admin_repository.dart';
import '../models/transport_route_model.dart';

class TransportController extends GetxController {
  TransportController({
    SchoolAdminRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  SchoolAdminRepository? _repository;
  final bool autoFetch;

  SchoolAdminRepository get repository =>
      _repository ??= SchoolAdminRepository();

  final RxList<TransportRouteModel> items = <TransportRouteModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchRoutes();
  }

  Future<void> fetchRoutes() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final list = await repository.runGuarded<List<TransportRouteModel>>(
        (auth) => repository.api.getTransportRoutes(auth),
        (data) => ((data['routes'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) =>
                TransportRouteModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        'Unable to load transport routes.',
      );
      items.assignAll(list);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> createRoute(Map<String, dynamic> payload) async {
    try {
      final created = await repository.runGuarded<TransportRouteModel>(
        (auth) => repository.api.createTransportRoute(auth, payload),
        (data) => TransportRouteModel.fromJson(
          Map<String, dynamic>.from((data['route'] as Map?) ?? {}),
        ),
        'Unable to save route.',
      );
      items.insert(0, created);
      return true;
    } catch (e) {
      Get.snackbar(
        'Save Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<void> deleteRoute(String id) async {
    try {
      await repository.runGuarded<void>(
        (auth) => repository.api.deleteTransportRoute(auth, id),
        (_) {},
        'Unable to delete route.',
      );
      items.removeWhere((r) => r.id == id);
    } catch (e) {
      Get.snackbar(
        'Delete Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}

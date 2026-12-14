import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/dashboard/controllers/dashboard_controller.dart';
import 'package:ramyaedu_app/services/api/school_admin_repository.dart';
import '../models/school_class_model.dart';

class ClassesController extends GetxController {
  ClassesController({
    SchoolAdminRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  SchoolAdminRepository? _repository;
  final bool autoFetch;

  SchoolAdminRepository get repository =>
      _repository ??= SchoolAdminRepository();

  final RxList<SchoolClassModel> items = <SchoolClassModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchClasses();
  }

  Future<void> fetchClasses() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final list = await repository.runGuarded<List<SchoolClassModel>>(
        (auth) => repository.api.getClasses(auth),
        (data) => ((data['classes'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => SchoolClassModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        'Unable to load classes.',
      );
      items.assignAll(list);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> saveClass(SchoolClassModel model, {required bool isEdit}) async {
    try {
      final saved = await repository.runGuarded<SchoolClassModel>(
        (auth) => isEdit
            ? repository.api.updateClass(auth, model.id, model.toPayload())
            : repository.api.createClass(auth, model.toPayload()),
        (data) => SchoolClassModel.fromJson(
          Map<String, dynamic>.from((data['schoolClass'] as Map?) ?? {}),
        ),
        'Unable to save class.',
      );
      if (isEdit) {
        final idx = items.indexWhere((c) => c.id == saved.id);
        if (idx != -1) items[idx] = saved;
      } else {
        items.add(saved);
      }
      DashboardController.refreshIfRegistered();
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

  Future<void> deleteClass(String id) async {
    try {
      await repository.runGuarded<void>(
        (auth) => repository.api.deleteClass(auth, id),
        (_) {},
        'Unable to delete class.',
      );
      items.removeWhere((c) => c.id == id);
      DashboardController.refreshIfRegistered();
    } catch (e) {
      Get.snackbar(
        'Delete Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}

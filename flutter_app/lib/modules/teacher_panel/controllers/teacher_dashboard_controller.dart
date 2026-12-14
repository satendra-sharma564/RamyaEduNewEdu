import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/teacher_panel/models/teacher_portal_models.dart';
import 'package:ramyaedu_app/modules/teacher_panel/services/teacher_repository.dart';

class TeacherDashboardController extends GetxController {
  TeacherDashboardController({
    TeacherRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  TeacherRepository? _repository;
  final bool autoFetch;

  TeacherRepository get repository => _repository ??= TeacherRepository();

  final Rx<TeacherDashboardModel> dashboard =
      const TeacherDashboardModel().obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchDashboard();
  }

  static void refreshIfRegistered() {
    if (Get.isRegistered<TeacherDashboardController>()) {
      final ctrl = Get.find<TeacherDashboardController>();
      if (ctrl.autoFetch) {
        ctrl.fetchDashboard();
      }
    }
  }

  Future<void> fetchDashboard() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final localDate = DateTime.now().toIso8601String().split('T').first;
      final parsed = await repository.runGuarded<TeacherDashboardModel>(
        (auth) => repository.api.getDashboard(auth, date: localDate),
        (data) => TeacherDashboardModel.fromJson(
          Map<String, dynamic>.from((data['dashboard'] as Map?) ?? {}),
        ),
        'Unable to load teacher dashboard.',
      );
      dashboard.value = parsed;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }
}

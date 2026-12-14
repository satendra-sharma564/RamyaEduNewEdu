import 'package:get/get.dart';

import 'package:ramyaedu_app/services/api/school_admin_repository.dart';
import '../models/examination_model.dart';

class ExaminationsController extends GetxController {
  ExaminationsController({
    SchoolAdminRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  SchoolAdminRepository? _repository;
  final bool autoFetch;

  SchoolAdminRepository get repository =>
      _repository ??= SchoolAdminRepository();

  final RxList<ExaminationModel> items = <ExaminationModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchExaminations();
  }

  Future<void> fetchExaminations() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final list = await repository.runGuarded<List<ExaminationModel>>(
        (auth) => repository.api.getExaminations(auth),
        (data) => ((data['examinations'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => ExaminationModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        'Unable to load examinations.',
      );
      items.assignAll(list);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> createExam(Map<String, dynamic> payload) async {
    try {
      final created = await repository.runGuarded<ExaminationModel>(
        (auth) => repository.api.createExamination(auth, payload),
        (data) => ExaminationModel.fromJson(
          Map<String, dynamic>.from((data['examination'] as Map?) ?? {}),
        ),
        'Unable to save examination.',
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

  Future<bool> saveResults(
    String examId,
    List<ExamResultEntry> results,
  ) async {
    try {
      await repository.runGuarded<void>(
        (auth) => repository.api.saveExamResults(auth, examId, {
          'results': results.map((r) => r.toPayload()).toList(),
        }),
        (_) {},
        'Unable to save marks.',
      );
      await fetchExaminations();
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

  Future<void> deleteExam(String id) async {
    try {
      await repository.runGuarded<void>(
        (auth) => repository.api.deleteExamination(auth, id),
        (_) {},
        'Unable to delete examination.',
      );
      items.removeWhere((e) => e.id == id);
    } catch (e) {
      Get.snackbar(
        'Delete Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}

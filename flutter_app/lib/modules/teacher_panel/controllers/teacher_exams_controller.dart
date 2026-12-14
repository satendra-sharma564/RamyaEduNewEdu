import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/examinations/models/examination_model.dart';
import 'package:ramyaedu_app/modules/teacher_panel/services/teacher_repository.dart';

class TeacherExamsController extends GetxController {
  TeacherExamsController({
    TeacherRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  TeacherRepository? _repository;
  final bool autoFetch;

  TeacherRepository get repository => _repository ??= TeacherRepository();

  final RxList<ExaminationModel> exams = <ExaminationModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchExams();
  }

  Future<void> fetchExams() async {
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
      exams.assignAll(list);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> saveMarks(
    String examId,
    List<ExamResultEntry> results,
  ) async {
    try {
      final updated = await repository.runGuarded<ExaminationModel>(
        (auth) => repository.api.saveExamResults(auth, examId, {
          'results': results
              .map((r) => {
                    'studentName': r.studentName,
                    'admissionNo': r.admissionNo,
                    'marksObtained': r.marksObtained,
                    'remarks': r.remarks,
                  })
              .toList(),
        }),
        (data) => ExaminationModel.fromJson(
          Map<String, dynamic>.from((data['examination'] as Map?) ?? {}),
        ),
        'Unable to save marks.',
      );
      final idx = exams.indexWhere((e) => e.id == examId);
      if (idx != -1) exams[idx] = updated;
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
}

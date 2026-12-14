import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/teacher_panel/models/teacher_portal_models.dart';
import 'package:ramyaedu_app/modules/teacher_panel/services/teacher_repository.dart';

class TeacherClassesController extends GetxController {
  TeacherClassesController({
    TeacherRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  TeacherRepository? _repository;
  final bool autoFetch;

  TeacherRepository get repository => _repository ??= TeacherRepository();

  final RxList<TeacherClassItem> classes = <TeacherClassItem>[].obs;
  final RxList<TeacherStudentSummary> students = <TeacherStudentSummary>[].obs;
  final RxString selectedClassFilter = 'All'.obs;
  final RxString searchQuery = ''.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchData();
  }

  Future<void> fetchData() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      await repository.runGuarded<void>(
        (auth) => repository.api.getClassesAndStudents(auth),
        (data) {
          final cls = ((data['classes'] as List?) ?? const [])
              .whereType<Map>()
              .map(
                (e) => TeacherClassItem.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList();
          final stu = ((data['students'] as List?) ?? const [])
              .whereType<Map>()
              .map(
                (e) => TeacherStudentSummary.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList();
          classes.assignAll(cls);
          students.assignAll(stu);
        },
        'Unable to load classes & students.',
      );
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  List<TeacherStudentSummary> get filteredStudents {
    final q = searchQuery.value.trim().toLowerCase();
    return students.where((s) {
      final clsOk = selectedClassFilter.value == 'All' ||
          s.className == selectedClassFilter.value;
      if (!clsOk) return false;
      if (q.isEmpty) return true;
      return s.name.toLowerCase().contains(q) ||
          s.admissionNo.toLowerCase().contains(q) ||
          s.className.toLowerCase().contains(q);
    }).toList();
  }
}

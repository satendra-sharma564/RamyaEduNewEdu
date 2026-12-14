import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/teacher_panel/models/teacher_portal_models.dart';
import 'package:ramyaedu_app/modules/teacher_panel/services/teacher_repository.dart';
import 'package:ramyaedu_app/modules/timetable/models/timetable_slot_model.dart';

class TeacherTimetableController extends GetxController {
  TeacherTimetableController({
    TeacherRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  TeacherRepository? _repository;
  final bool autoFetch;

  TeacherRepository get repository => _repository ??= TeacherRepository();

  final RxList<TimetableSlotModel> slots = <TimetableSlotModel>[].obs;
  final RxString selectedDay = 'All'.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchTimetable();
  }

  List<TimetableSlotModel> get filteredSlots => selectedDay.value == 'All'
      ? slots
      : slots.where((s) => s.dayOfWeek == selectedDay.value).toList();

  Future<void> fetchTimetable() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final list = await repository.runGuarded<List<TimetableSlotModel>>(
        (auth) => repository.api.getTimetable(auth),
        (data) => ((data['slots'] as List?) ?? const [])
            .whereType<Map>()
            .map(
              (e) => TimetableSlotModel.fromJson(Map<String, dynamic>.from(e)),
            )
            .toList(),
        'Unable to load timetable.',
      );
      slots.assignAll(list);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }
}

class TeacherNoticesController extends GetxController {
  TeacherNoticesController({
    TeacherRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  TeacherRepository? _repository;
  final bool autoFetch;

  TeacherRepository get repository => _repository ??= TeacherRepository();

  final RxList<TeacherNoticeSummary> notices = <TeacherNoticeSummary>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchNotices();
  }

  Future<void> fetchNotices() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final list = await repository.runGuarded<List<TeacherNoticeSummary>>(
        (auth) => repository.api.getNotices(auth),
        (data) => ((data['notices'] as List?) ?? const [])
            .whereType<Map>()
            .map(
              (e) =>
                  TeacherNoticeSummary.fromJson(Map<String, dynamic>.from(e)),
            )
            .toList(),
        'Unable to load notices.',
      );
      notices.assignAll(list);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }
}

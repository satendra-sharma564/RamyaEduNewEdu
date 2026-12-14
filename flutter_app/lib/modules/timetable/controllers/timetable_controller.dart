import 'package:get/get.dart';

import 'package:ramyaedu_app/services/api/school_admin_repository.dart';
import '../models/timetable_slot_model.dart';

class TimetableController extends GetxController {
  TimetableController({
    SchoolAdminRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  SchoolAdminRepository? _repository;
  final bool autoFetch;

  SchoolAdminRepository get repository =>
      _repository ??= SchoolAdminRepository();

  final RxList<TimetableSlotModel> slots = <TimetableSlotModel>[].obs;
  final RxString selectedDay = 'All'.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchTimetable();
  }

  Future<void> fetchTimetable() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final list = await repository.runGuarded<List<TimetableSlotModel>>(
        (auth) => repository.api.getTimetable(auth),
        (data) => ((data['slots'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) =>
                TimetableSlotModel.fromJson(Map<String, dynamic>.from(e)))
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

  Future<bool> saveSlot(TimetableSlotModel slot) async {
    try {
      final saved = await repository.runGuarded<TimetableSlotModel>(
        (auth) => repository.api.saveTimetableSlot(auth, slot.toPayload()),
        (data) => TimetableSlotModel.fromJson(
          Map<String, dynamic>.from((data['slot'] as Map?) ?? {}),
        ),
        'Unable to save timetable slot.',
      );
      slots.removeWhere((s) => s.id == saved.id);
      slots.add(saved);
      slots.sort((a, b) => a.periodNumber.compareTo(b.periodNumber));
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

  Future<void> deleteSlot(String id) async {
    try {
      await repository.runGuarded<void>(
        (auth) => repository.api.deleteTimetableSlot(auth, id),
        (_) {},
        'Unable to delete timetable slot.',
      );
      slots.removeWhere((s) => s.id == id);
    } catch (e) {
      Get.snackbar(
        'Delete Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  List<TimetableSlotModel> get filteredSlots => selectedDay.value == 'All'
      ? slots
      : slots.where((s) => s.dayOfWeek == selectedDay.value).toList();
}

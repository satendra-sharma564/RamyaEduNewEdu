
import 'package:get/get.dart';

import '../../models/schools/school_model.dart';
import '../../services/schools/schools_repository.dart';

class SchoolsController extends GetxController {
  SchoolsController(this._repository);

  final SchoolsRepository _repository;

  final RxList<SchoolModel> schools = <SchoolModel>[].obs;

  final RxString searchQuery = ''.obs;
  final RxString selectedStatus = 'All'.obs;

  final RxBool isLoading = false.obs;
  final RxBool isCreating = false.obs;
  final RxString errorMessage = ''.obs;

  List<SchoolModel> get filteredSchools {
    return schools.where((school) {
      final query = searchQuery.value.toLowerCase();

      final matchesSearch =
          school.schoolName.toLowerCase().contains(query) ||
          school.schoolCode.toLowerCase().contains(query) ||
          school.city.toLowerCase().contains(query);

      final matchesStatus = selectedStatus.value == 'All' ||
          school.status.toLowerCase() ==
              selectedStatus.value.toLowerCase();

      return matchesSearch && matchesStatus;
    }).toList();
  }

  int get totalSchools => schools.length;

  int get activeSchools =>
      schools.where((school) => school.status == 'active').length;

  int get inactiveSchools =>
      schools.where((school) => school.status == 'inactive').length;

  @override
  void onInit() {
    super.onInit();
    fetchSchools();
  }

  Future<void> fetchSchools() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await _repository.getSchools();
      schools.assignAll(result);
    } catch (error) {
      errorMessage.value = error.toString().replaceFirst(
            'Exception: ',
            '',
          );
    } finally {
      isLoading.value = false;
    }
  }

  void updateSearch(String value) {
    searchQuery.value = value;
  }

  void updateStatusFilter(String value) {
    selectedStatus.value = value;
  }

  void addSchool(SchoolModel school) {
    schools.add(school);
  }

  void updateSchool(SchoolModel updatedSchool) {
    final index = schools.indexWhere(
      (school) => school.id == updatedSchool.id,
    );

    if (index != -1) {
      schools[index] = updatedSchool;
    }
  }

  Future<bool> createSchool(
    Map<String, dynamic> schoolData,
  ) async {
    isCreating.value = true;
    errorMessage.value = '';

    try {
      await _repository.createSchool(schoolData);
      await fetchSchools();
      return true;
    } catch (error) {
      errorMessage.value = error.toString().replaceFirst(
            'Exception: ',
            '',
          );
      return false;
    } finally {
      isCreating.value = false;
    }
  }
}

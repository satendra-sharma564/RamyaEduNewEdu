import 'package:get/get.dart';

import '../models/school_profile_model.dart';
import '../services/school_profile_repository.dart';

class SchoolProfileController extends GetxController {
  final SchoolProfileRepository _repository = SchoolProfileRepository();

  final Rxn<SchoolProfileModel> school = Rxn<SchoolProfileModel>();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchSchoolProfile();
  }

  Future<void> fetchSchoolProfile() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      school.value = await _repository.getMySchool();
    } catch (error) {
      errorMessage.value = error.toString().replaceFirst(
            'Exception: ',
            '',
          );
    } finally {
      isLoading.value = false;
    }
  }
}

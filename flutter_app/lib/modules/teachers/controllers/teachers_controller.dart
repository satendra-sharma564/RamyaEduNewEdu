import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/dashboard/controllers/dashboard_controller.dart';
import 'package:ramyaedu_app/services/api/school_admin_repository.dart';
import '../models/staff_member_model.dart';

class TeachersController extends GetxController {
  TeachersController({
    SchoolAdminRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  SchoolAdminRepository? _repository;
  final bool autoFetch;

  SchoolAdminRepository get repository =>
      _repository ??= SchoolAdminRepository();

  final RxList<StaffMemberModel> items = <StaffMemberModel>[].obs;
  final RxString searchQuery = ''.obs;
  final RxString roleFilter = 'All'.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) {
      fetchStaff();
    }
  }

  Future<void> fetchStaff() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final list = await repository.runGuarded<List<StaffMemberModel>>(
        (auth) => repository.api.getStaff(auth),
        (data) => ((data['staff'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => StaffMemberModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        'Unable to load teachers & staff.',
      );
      items.assignAll(list);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> saveStaff(
    StaffMemberModel model, {
    required bool isEdit,
    bool createLogin = false,
    String password = '',
  }) async {
    try {
      final saved = await repository.runGuarded<StaffMemberModel>(
        (auth) => isEdit
            ? repository.api.updateStaff(auth, model.id, model.toPayload())
            : repository.api.createStaff(
                auth,
                model.toPayload(createLogin: createLogin, password: password),
              ),
        (data) => StaffMemberModel.fromJson(
          Map<String, dynamic>.from((data['staffMember'] as Map?) ?? {}),
        ),
        'Unable to save staff member.',
      );
      if (isEdit) {
        final idx = items.indexWhere((s) => s.id == saved.id);
        if (idx != -1) items[idx] = saved;
      } else {
        items.insert(0, saved);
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

  Future<bool> provisionLogin({
    required String staffId,
    required String email,
    required String password,
  }) async {
    try {
      final updated = await repository.runGuarded<StaffMemberModel>(
        (auth) => repository.api.provisionStaffLogin(auth, staffId, {
          'email': email,
          'password': password,
        }),
        (data) => StaffMemberModel.fromJson(
          Map<String, dynamic>.from((data['staffMember'] as Map?) ?? {}),
        ),
        'Unable to provision login.',
      );
      final idx = items.indexWhere((s) => s.id == staffId);
      if (idx != -1) items[idx] = updated;
      return true;
    } catch (e) {
      Get.snackbar(
        'Login Setup Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<void> deleteStaff(String id) async {
    try {
      await repository.runGuarded<void>(
        (auth) => repository.api.deleteStaff(auth, id),
        (_) {},
        'Unable to delete staff member.',
      );
      items.removeWhere((e) => e.id == id);
      DashboardController.refreshIfRegistered();
      Get.snackbar(
        'Deleted',
        'Staff member removed cleanly.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Delete Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  List<StaffMemberModel> get filteredItems {
    final q = searchQuery.value.trim().toLowerCase();
    return items.where((item) {
      final roleOk =
          roleFilter.value == 'All' || item.roleCategory == roleFilter.value;
      if (!roleOk) return false;
      if (q.isEmpty) return true;
      return item.name.toLowerCase().contains(q) ||
          item.employeeId.toLowerCase().contains(q) ||
          item.subjectOrDepartment.toLowerCase().contains(q) ||
          item.phone.toLowerCase().contains(q);
    }).toList();
  }
}

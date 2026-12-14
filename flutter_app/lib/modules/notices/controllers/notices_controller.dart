import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/dashboard/controllers/dashboard_controller.dart';
import 'package:ramyaedu_app/services/api/school_admin_repository.dart';
import '../models/notice_item_model.dart';

class NoticesController extends GetxController {
  NoticesController({
    SchoolAdminRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  SchoolAdminRepository? _repository;
  final bool autoFetch;

  SchoolAdminRepository get repository =>
      _repository ??= SchoolAdminRepository();

  final RxList<NoticeItemModel> notices = <NoticeItemModel>[].obs;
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
      final list = await repository.runGuarded<List<NoticeItemModel>>(
        (auth) => repository.api.getNotices(auth),
        (data) => ((data['notices'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => NoticeItemModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        'Unable to load notice board.',
      );
      notices.assignAll(list);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> publishNotice(Map<String, dynamic> payload) async {
    try {
      final created = await repository.runGuarded<NoticeItemModel>(
        (auth) => repository.api.createNotice(auth, payload),
        (data) => NoticeItemModel.fromJson(
          Map<String, dynamic>.from((data['notice'] as Map?) ?? {}),
        ),
        'Unable to publish notice.',
      );
      notices.insert(0, created);
      DashboardController.refreshIfRegistered();
      return true;
    } catch (e) {
      Get.snackbar(
        'Publish Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<void> deleteNotice(String id) async {
    try {
      await repository.runGuarded<void>(
        (auth) => repository.api.deleteNotice(auth, id),
        (_) {},
        'Unable to delete notice.',
      );
      notices.removeWhere((n) => n.id == id);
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

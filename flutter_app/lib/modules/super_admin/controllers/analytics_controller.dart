import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/super_admin/models/platform_settings_model.dart';
import 'package:ramyaedu_app/modules/super_admin/services/super_admin_repository.dart';

class AnalyticsController extends GetxController {
  AnalyticsController({
    SuperAdminRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  SuperAdminRepository? _repository;
  final bool autoFetch;

  SuperAdminRepository get repository =>
      _repository ??= SuperAdminRepository();

  final Rx<PlatformAnalyticsModel> analytics =
      const PlatformAnalyticsModel().obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchAnalytics();
  }

  Future<void> fetchAnalytics() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final parsed = await repository.runGuarded<PlatformAnalyticsModel>(
        (auth) => repository.api.getAnalytics(auth),
        (data) => PlatformAnalyticsModel.fromJson(
          Map<String, dynamic>.from((data['analytics'] as Map?) ?? {}),
        ),
        'Unable to load platform analytics.',
      );
      analytics.value = parsed;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }
}

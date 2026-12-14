import 'package:get/get.dart';

import 'package:ramyaedu_app/services/api/school_admin_repository.dart';
import '../models/communication_message_model.dart';

class CommunicationController extends GetxController {
  CommunicationController({
    SchoolAdminRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  SchoolAdminRepository? _repository;
  final bool autoFetch;

  SchoolAdminRepository get repository =>
      _repository ??= SchoolAdminRepository();

  final RxList<CommunicationMessageModel> messages =
      <CommunicationMessageModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchMessages();
  }

  Future<void> fetchMessages() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final list =
          await repository.runGuarded<List<CommunicationMessageModel>>(
        (auth) => repository.api.getCommunications(auth),
        (data) => ((data['messages'] as List?) ?? const [])
            .whereType<Map>()
            .map(
              (e) => CommunicationMessageModel.fromJson(
                Map<String, dynamic>.from(e),
              ),
            )
            .toList(),
        'Unable to load communication logs.',
      );
      messages.assignAll(list);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> sendMessage(Map<String, dynamic> payload) async {
    try {
      final created = await repository.runGuarded<CommunicationMessageModel>(
        (auth) => repository.api.sendCommunication(auth, payload),
        (data) => CommunicationMessageModel.fromJson(
          Map<String, dynamic>.from((data['record'] as Map?) ?? {}),
        ),
        'Unable to send communication.',
      );
      messages.insert(0, created);
      return true;
    } catch (e) {
      Get.snackbar(
        'Send Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }
}

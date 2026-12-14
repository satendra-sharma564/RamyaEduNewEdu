import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/super_admin/controllers/super_admin_dashboard_controller.dart';
import 'package:ramyaedu_app/modules/super_admin/models/support_ticket_model.dart';
import 'package:ramyaedu_app/modules/super_admin/services/super_admin_repository.dart';

class SupportTicketsController extends GetxController {
  SupportTicketsController({
    SuperAdminRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  SuperAdminRepository? _repository;
  final bool autoFetch;

  SuperAdminRepository get repository =>
      _repository ??= SuperAdminRepository();

  final RxList<SupportTicketModel> items = <SupportTicketModel>[].obs;
  final RxString statusFilter = 'All'.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchTickets();
  }

  List<SupportTicketModel> get filteredItems => statusFilter.value == 'All'
      ? items
      : items.where((t) => t.status == statusFilter.value).toList();

  Future<void> fetchTickets() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final list = await repository.runGuarded<List<SupportTicketModel>>(
        (auth) => repository.api.getTickets(auth),
        (data) => ((data['tickets'] as List?) ?? const [])
            .whereType<Map>()
            .map(
              (e) => SupportTicketModel.fromJson(Map<String, dynamic>.from(e)),
            )
            .toList(),
        'Unable to load support tickets.',
      );
      items.assignAll(list);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> createTicket(Map<String, dynamic> payload) async {
    try {
      final created = await repository.runGuarded<SupportTicketModel>(
        (auth) => repository.api.createTicket(auth, payload),
        (data) => SupportTicketModel.fromJson(
          Map<String, dynamic>.from((data['ticket'] as Map?) ?? {}),
        ),
        'Unable to create support ticket.',
      );
      items.insert(0, created);
      SuperAdminDashboardController.refreshIfRegistered();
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

  Future<void> updateTicket(
    String id,
    String status, {
    String? resolutionNote,
  }) async {
    try {
      final body = <String, dynamic>{'status': status};
      if (resolutionNote != null) {
        body['resolutionNote'] = resolutionNote;
      }
      final updated = await repository.runGuarded<SupportTicketModel>(
        (auth) => repository.api.updateTicket(auth, id, body),
        (data) => SupportTicketModel.fromJson(
          Map<String, dynamic>.from((data['ticket'] as Map?) ?? {}),
        ),
        'Unable to update support ticket.',
      );
      final idx = items.indexWhere((t) => t.id == id);
      if (idx != -1) items[idx] = updated;
      SuperAdminDashboardController.refreshIfRegistered();
    } catch (e) {
      Get.snackbar(
        'Update Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> deleteTicket(String id) async {
    try {
      await repository.runGuarded<void>(
        (auth) => repository.api.deleteTicket(auth, id),
        (_) {},
        'Unable to delete support ticket.',
      );
      items.removeWhere((t) => t.id == id);
      SuperAdminDashboardController.refreshIfRegistered();
    } catch (e) {
      Get.snackbar(
        'Delete Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}

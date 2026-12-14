import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/fees/models/fee_invoice_model.dart';
import 'package:ramyaedu_app/modules/library/models/library_book_model.dart';
import 'package:ramyaedu_app/modules/staff_panel/models/staff_portal_models.dart';
import 'package:ramyaedu_app/modules/staff_panel/services/staff_portal_repository.dart';
import 'package:ramyaedu_app/modules/student_panel/models/student_portal_models.dart';
import 'package:ramyaedu_app/modules/transport/models/transport_route_model.dart';

class StaffPortalDashboardController extends GetxController {
  StaffPortalDashboardController({
    StaffPortalRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  StaffPortalRepository? _repository;
  final bool autoFetch;

  StaffPortalRepository get repository =>
      _repository ??= StaffPortalRepository();

  final Rx<StaffPortalDashboardModel> dashboard =
      const StaffPortalDashboardModel().obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchDashboard();
  }

  static void refreshIfRegistered() {
    if (Get.isRegistered<StaffPortalDashboardController>()) {
      final ctrl = Get.find<StaffPortalDashboardController>();
      if (ctrl.autoFetch) ctrl.fetchDashboard();
    }
  }

  Future<void> fetchDashboard() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      dashboard.value = await repository.runGuarded<StaffPortalDashboardModel>(
        (auth) => repository.api.getDashboard(auth),
        StaffPortalDashboardModel.fromJson,
        'Unable to load staff dashboard.',
      );
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }
}

class StaffTransportController extends GetxController {
  StaffTransportController({
    StaffPortalRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  StaffPortalRepository? _repository;
  final bool autoFetch;

  StaffPortalRepository get repository =>
      _repository ??= StaffPortalRepository();

  final RxList<TransportRouteModel> routes = <TransportRouteModel>[].obs;
  final RxString statusFilter = 'All'.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchRoutes();
  }

  List<TransportRouteModel> get filteredRoutes {
    if (statusFilter.value == 'All') return routes;
    return routes.where((r) => r.status == statusFilter.value).toList();
  }

  Future<void> fetchRoutes() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      routes.value = await repository.runGuarded<List<TransportRouteModel>>(
        (auth) => repository.api.getTransportRoutes(auth),
        (data) {
          final raw = (data['routes'] as List?) ?? const [];
          return raw
              .whereType<Map>()
              .map(
                (e) =>
                    TransportRouteModel.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList();
        },
        'Unable to load transport routes.',
      );
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> toggleRouteStatus(TransportRouteModel route) async {
    final nextStatus = route.status == 'Active' ? 'Maintenance' : 'Active';
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final updated = await repository.runGuarded<TransportRouteModel>(
        (auth) => repository.api.updateTransportStatus(auth, route.id, {
          'status': nextStatus,
        }),
        (data) => TransportRouteModel.fromJson(
          Map<String, dynamic>.from((data['route'] as Map?) ?? {}),
        ),
        'Unable to update route status.',
      );
      final idx = routes.indexWhere((r) => r.id == route.id);
      if (idx != -1) {
        routes[idx] = updated;
      } else {
        await fetchRoutes();
      }
      StaffPortalDashboardController.refreshIfRegistered();
      return true;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}

class StaffLibraryController extends GetxController {
  StaffLibraryController({
    StaffPortalRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  StaffPortalRepository? _repository;
  final bool autoFetch;

  StaffPortalRepository get repository =>
      _repository ??= StaffPortalRepository();

  final RxList<LibraryBookModel> books = <LibraryBookModel>[].obs;
  final RxString searchQuery = ''.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchBooks();
  }

  List<LibraryBookModel> get filteredBooks {
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return books;
    return books.where((b) {
      return b.title.toLowerCase().contains(q) ||
          b.author.toLowerCase().contains(q) ||
          b.category.toLowerCase().contains(q) ||
          b.isbn.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> fetchBooks() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      books.value = await repository.runGuarded<List<LibraryBookModel>>(
        (auth) => repository.api.getLibraryBooks(auth),
        (data) {
          final raw = (data['books'] as List?) ?? const [];
          return raw
              .whereType<Map>()
              .map(
                (e) => LibraryBookModel.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList();
        },
        'Unable to load library catalog.',
      );
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> addBook(Map<String, dynamic> body) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final created = await repository.runGuarded<LibraryBookModel>(
        (auth) => repository.api.createLibraryBook(auth, body),
        (data) => LibraryBookModel.fromJson(
          Map<String, dynamic>.from((data['book'] as Map?) ?? {}),
        ),
        'Unable to add book.',
      );
      books.insert(0, created);
      StaffPortalDashboardController.refreshIfRegistered();
      return true;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updateCirculation({
    required String bookId,
    required String action,
    String borrower = '',
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final updated = await repository.runGuarded<LibraryBookModel>(
        (auth) => repository.api.updateLibraryCirculation(auth, bookId, {
          'action': action,
          'borrower': borrower,
        }),
        (data) => LibraryBookModel.fromJson(
          Map<String, dynamic>.from((data['book'] as Map?) ?? {}),
        ),
        'Unable to update circulation.',
      );
      final idx = books.indexWhere((b) => b.id == bookId);
      if (idx != -1) {
        books[idx] = updated;
      } else {
        await fetchBooks();
      }
      StaffPortalDashboardController.refreshIfRegistered();
      return true;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}

class StaffFeesController extends GetxController {
  StaffFeesController({
    StaffPortalRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  StaffPortalRepository? _repository;
  final bool autoFetch;

  StaffPortalRepository get repository =>
      _repository ??= StaffPortalRepository();

  final RxList<FeeInvoiceModel> invoices = <FeeInvoiceModel>[].obs;
  final RxString searchQuery = ''.obs;
  final RxString statusFilter = 'All'.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchInvoices();
  }

  List<FeeInvoiceModel> get filteredInvoices {
    final q = searchQuery.value.trim().toLowerCase();
    return invoices.where((inv) {
      final matchesFilter = statusFilter.value == 'All'
          ? true
          : statusFilter.value == 'Unpaid'
              ? inv.status != 'Paid'
              : inv.status == statusFilter.value;
      if (!matchesFilter) return false;
      if (q.isEmpty) return true;
      return inv.studentName.toLowerCase().contains(q) ||
          inv.admissionNo.toLowerCase().contains(q) ||
          inv.feeTitle.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> fetchInvoices() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      invoices.value = await repository.runGuarded<List<FeeInvoiceModel>>(
        (auth) => repository.api.getFees(auth),
        (data) {
          final raw = (data['fees'] as List?) ?? const [];
          return raw
              .whereType<Map>()
              .map(
                (e) => FeeInvoiceModel.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList();
        },
        'Unable to load fee invoices.',
      );
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> collectPayment({
    required String feeId,
    required double amountPaid,
    required String paymentMethod,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final updated = await repository.runGuarded<FeeInvoiceModel>(
        (auth) => repository.api.collectFeePayment(auth, feeId, {
          'amountPaid': amountPaid,
          'paymentMethod': paymentMethod,
        }),
        (data) => FeeInvoiceModel.fromJson(
          Map<String, dynamic>.from((data['fee'] as Map?) ?? {}),
        ),
        'Unable to record payment.',
      );
      final idx = invoices.indexWhere((i) => i.id == feeId);
      if (idx != -1) {
        invoices[idx] = updated;
      } else {
        await fetchInvoices();
      }
      StaffPortalDashboardController.refreshIfRegistered();
      return true;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}

class StaffNoticesDirectoryController extends GetxController {
  StaffNoticesDirectoryController({
    StaffPortalRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  StaffPortalRepository? _repository;
  final bool autoFetch;

  StaffPortalRepository get repository =>
      _repository ??= StaffPortalRepository();

  final RxList<StudentPortalNoticeItem> notices =
      <StudentPortalNoticeItem>[].obs;
  final RxList<StaffDirectoryEntry> directory = <StaffDirectoryEntry>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchNoticesAndDirectory();
  }

  Future<void> fetchNoticesAndDirectory() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      await repository.runGuarded<void>(
        (auth) => repository.api.getNoticesAndDirectory(auth),
        (data) {
          final nRaw = (data['notices'] as List?) ?? const [];
          final dRaw = (data['staffDirectory'] as List?) ?? const [];
          notices.value = nRaw
              .whereType<Map>()
              .map(
                (e) => StudentPortalNoticeItem.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList();
          directory.value = dRaw
              .whereType<Map>()
              .map(
                (e) =>
                    StaffDirectoryEntry.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList();
        },
        'Unable to load notices and staff directory.',
      );
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }
}

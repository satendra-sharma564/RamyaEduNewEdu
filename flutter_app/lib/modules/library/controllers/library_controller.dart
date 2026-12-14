import 'package:get/get.dart';

import 'package:ramyaedu_app/services/api/school_admin_repository.dart';
import '../models/library_book_model.dart';

class LibraryController extends GetxController {
  LibraryController({
    SchoolAdminRepository? repository,
    this.autoFetch = true,
  }) : _repository = repository;

  SchoolAdminRepository? _repository;
  final bool autoFetch;

  SchoolAdminRepository get repository =>
      _repository ??= SchoolAdminRepository();

  final RxList<LibraryBookModel> books = <LibraryBookModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (autoFetch) fetchBooks();
  }

  Future<void> fetchBooks() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final list = await repository.runGuarded<List<LibraryBookModel>>(
        (auth) => repository.api.getLibraryBooks(auth),
        (data) => ((data['books'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => LibraryBookModel.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
        'Unable to load library catalog.',
      );
      books.assignAll(list);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> createBook(Map<String, dynamic> payload) async {
    try {
      final created = await repository.runGuarded<LibraryBookModel>(
        (auth) => repository.api.createLibraryBook(auth, payload),
        (data) => LibraryBookModel.fromJson(
          Map<String, dynamic>.from((data['book'] as Map?) ?? {}),
        ),
        'Unable to save book.',
      );
      books.insert(0, created);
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

  Future<bool> circulateBook({
    required String id,
    required String action,
    String borrower = '',
  }) async {
    try {
      final updated = await repository.runGuarded<LibraryBookModel>(
        (auth) => repository.api.circulateLibraryBook(auth, id, {
          'action': action,
          'borrower': borrower,
        }),
        (data) => LibraryBookModel.fromJson(
          Map<String, dynamic>.from((data['book'] as Map?) ?? {}),
        ),
        'Unable to update book circulation.',
      );
      final idx = books.indexWhere((b) => b.id == id);
      if (idx != -1) {
        books[idx] = updated;
      }
      return true;
    } catch (e) {
      Get.snackbar(
        'Circulation Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<void> deleteBook(String id) async {
    try {
      await repository.runGuarded<void>(
        (auth) => repository.api.deleteLibraryBook(auth, id),
        (_) {},
        'Unable to delete book.',
      );
      books.removeWhere((b) => b.id == id);
    } catch (e) {
      Get.snackbar(
        'Delete Failed',
        e.toString().replaceFirst('Exception: ', ''),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}

import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:public_file_saver/public_file_saver.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:ramyaedu_app/modules/dashboard/controllers/dashboard_controller.dart';
import '../models/google_drive_models.dart';
import '../services/google_drive_repository.dart';

class GoogleDriveController extends GetxController {
  GoogleDriveController({
    GoogleDriveRepository? repository,
    this.autoLoad = true,
  }) : _repository = repository;

  GoogleDriveRepository? _repository;
  final bool autoLoad;

  GoogleDriveRepository get repository =>
      _repository ??= GoogleDriveRepository();

  final Rxn<GoogleDriveStatusModel> driveStatus = Rxn<GoogleDriveStatusModel>();
  final RxList<SchoolDocumentItem> documents = <SchoolDocumentItem>[].obs;

  final RxBool isLoadingStatus = false.obs;
  final RxBool isLoadingDocs = false.obs;
  final RxBool isUploadingDoc = false.obs;
  final RxBool isConnecting = false.obs;
  final RxBool isDisconnecting = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString pendingOAuthUrl = ''.obs;
  Timer? _connectPollTimer;

  @override
  void onInit() {
    super.onInit();
    if (autoLoad) {
      refreshAll();
    }
  }

  Future<void> refreshAll() async {
    await Future.wait([
      fetchStatus(),
      fetchDocuments(),
    ]);
  }

  Future<void> fetchStatus() async {
    try {
      isLoadingStatus.value = true;
      errorMessage.value = '';
      driveStatus.value = await repository.getStatus();
    } catch (e) {
      errorMessage.value = _clean(e);
    } finally {
      isLoadingStatus.value = false;
    }
  }

  @override
  void onClose() {
    _connectPollTimer?.cancel();
    super.onClose();
  }

  Future<String?> generateConnectUrl() async {
    try {
      errorMessage.value = '';
      final url = await repository.getConnectUrl();
      pendingOAuthUrl.value = url;
      return url;
    } catch (e) {
      errorMessage.value = _clean(e);
      return null;
    }
  }

  Future<bool> connectDirectly({
    Future<bool> Function(Uri uri)? launcherOverride,
  }) async {
    if (isConnecting.value) return false;
    try {
      isConnecting.value = true;
      errorMessage.value = '';

      final url = await repository.getConnectUrl();
      pendingOAuthUrl.value = url;

      final uri = Uri.tryParse(url);
      if (uri == null || !uri.hasScheme) {
        throw Exception('Invalid Google authorization URL.');
      }

      final launched = launcherOverride != null
          ? await launcherOverride(uri)
          : await launchUrl(
              uri,
              mode: LaunchMode.externalApplication,
              webOnlyWindowName: kIsWeb ? '_self' : '_blank',
            );

      if (!launched) {
        throw Exception('Unable to open Google authorization page.');
      }

      if (!kIsWeb) {
        _startConnectPolling();
      }
      return true;
    } catch (e) {
      errorMessage.value = _clean(e);
      return false;
    } finally {
      isConnecting.value = false;
    }
  }

  void _startConnectPolling() {
    _connectPollTimer?.cancel();
    var ticks = 0;
    _connectPollTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      ticks++;
      if (ticks > 30) {
        timer.cancel();
        return;
      }
      try {
        final status = await repository.getStatus();
        driveStatus.value = status;
        if (status.connected) {
          timer.cancel();
          pendingOAuthUrl.value = '';
          Get.snackbar(
            'Google Drive',
            'Google Drive connected successfully.',
            snackPosition: SnackPosition.BOTTOM,
          );
          await fetchDocuments();
          DashboardController.refreshIfRegistered();
        }
      } catch (_) {
        // Ignore transient errors while waiting for user consent.
      }
    });
  }

  Future<void> disconnectDrive() async {
    try {
      isDisconnecting.value = true;
      errorMessage.value = '';
      final msg = await repository.disconnect();
      driveStatus.value = const GoogleDriveStatusModel(connected: false);
      pendingOAuthUrl.value = '';
      Get.snackbar('Google Drive', msg, snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar(
        'Disconnect Failed',
        _clean(e),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isDisconnecting.value = false;
    }
  }

  Future<void> fetchDocuments() async {
    try {
      isLoadingDocs.value = true;
      errorMessage.value = '';
      final list = await repository.getDocuments();
      documents.assignAll(list);
    } catch (e) {
      errorMessage.value = _clean(e);
    } finally {
      isLoadingDocs.value = false;
    }
  }

  Future<void> pickAndUploadDocument() async {
    if (isUploadingDoc.value) return;

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const [
          'pdf',
          'doc',
          'docx',
          'xls',
          'xlsx',
          'ppt',
          'pptx',
          'txt',
          'csv',
        ],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final file = result.files.first;
      if (file.size > 20 * 1024 * 1024) {
        Get.snackbar(
          'File Too Large',
          'Maximum document size is 20 MB.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      isUploadingDoc.value = true;
      await repository.uploadDocument(file);
      Get.snackbar(
        'Upload Successful',
        '${file.name} uploaded to Google Drive.',
        snackPosition: SnackPosition.BOTTOM,
      );
      await fetchDocuments();
      DashboardController.refreshIfRegistered();
    } catch (e) {
      Get.snackbar(
        'Upload Failed',
        _clean(e),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isUploadingDoc.value = false;
    }
  }

  Future<void> downloadDocument(SchoolDocumentItem doc) async {
    try {
      final bytes = await repository.downloadDocumentBytes(doc.fileId);
      await PublicFileSaver().save(
        bytes: bytes,
        fileName: doc.name,
        mimeType: doc.mimeType,
      );
      Get.snackbar(
        'Downloaded',
        '${doc.name} saved cleanly.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Download Failed',
        _clean(e),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> deleteDocument(SchoolDocumentItem doc) async {
    try {
      await repository.deleteDocument(doc.fileId);
      documents.removeWhere((item) => item.fileId == doc.fileId);
      DashboardController.refreshIfRegistered();
      Get.snackbar(
        'Deleted',
        '${doc.name} removed cleanly.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Delete Failed',
        _clean(e),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  String _clean(Object e) => e.toString().replaceFirst('Exception: ', '');
}

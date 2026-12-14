import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/school_admin/models/school_branding_model.dart';
import 'package:ramyaedu_app/modules/school_admin/services/school_branding_repository.dart';

class SchoolBrandingController extends GetxController {
  final SchoolBrandingRepository _repository = SchoolBrandingRepository();

  final Rxn<SchoolBrandingAsset> logo = Rxn<SchoolBrandingAsset>();
  final Rxn<SchoolBrandingAsset> banner = Rxn<SchoolBrandingAsset>();

  final Rxn<Uint8List> logoBytes = Rxn<Uint8List>();
  final Rxn<Uint8List> bannerBytes = Rxn<Uint8List>();

  final RxBool isLoading = false.obs;
  final RxBool isUploadingLogo = false.obs;
  final RxBool isUploadingBanner = false.obs;

  final RxBool isLoadingLogoPreview = false.obs;
  final RxBool isLoadingBannerPreview = false.obs;

  final RxString errorMessage = ''.obs;
  final RxString logoPreviewError = ''.obs;
  final RxString bannerPreviewError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchBranding();
  }

  Future<void> fetchBranding() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _repository.getBranding();

      logo.value = result.logo;
      banner.value = result.banner;

      await Future.wait([
        _loadPreview('logo', result.logo),
        _loadPreview('banner', result.banner),
      ]);
    } catch (error) {
      errorMessage.value = _cleanError(error);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadPreview(
    String type,
    SchoolBrandingAsset? asset,
  ) async {
    final previewLoading =
        type == 'logo' ? isLoadingLogoPreview : isLoadingBannerPreview;

    final previewBytes = type == 'logo' ? logoBytes : bannerBytes;

    final previewError = type == 'logo' ? logoPreviewError : bannerPreviewError;

    previewBytes.value = null;
    previewError.value = '';

    if (asset == null || asset.fileId.isEmpty) {
      return;
    }

    try {
      previewLoading.value = true;

      final bytes = await _repository.getBrandingImage(
        assetType: type,
        fileId: asset.fileId,
      );

      previewBytes.value = bytes;
    } catch (error) {
      previewError.value = _cleanError(error);
    } finally {
      previewLoading.value = false;
    }
  }

  Future<void> pickAndUpload(String assetType) async {
    if (assetType != 'logo' && assetType != 'banner') {
      return;
    }

    final uploading = assetType == 'logo' ? isUploadingLogo : isUploadingBanner;

    if (uploading.value) return;

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
        withData: true,
      );

      if (result == null || result.files.isEmpty) {
        return;
      }

      final file = result.files.first;

      if (file.size > 5 * 1024 * 1024) {
        Get.snackbar(
          'File Too Large',
          'Maximum allowed image size is 5 MB.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      if (file.bytes == null || file.bytes!.isEmpty) {
        Get.snackbar(
          'Invalid Image',
          'Unable to read selected image.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      uploading.value = true;

      await _repository.uploadBranding(
        assetType: assetType,
        file: file,
      );

      Get.snackbar(
        'Upload Successful',
        'School $assetType uploaded successfully.',
        snackPosition: SnackPosition.BOTTOM,
      );

      await fetchBranding();
    } catch (error) {
      Get.snackbar(
        'Upload Failed',
        _cleanError(error),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      uploading.value = false;
    }
  }

  String _cleanError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }
}

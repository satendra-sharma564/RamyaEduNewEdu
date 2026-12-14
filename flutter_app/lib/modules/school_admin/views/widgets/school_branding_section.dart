import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/modules/school_admin/controllers/school_branding_controller.dart';

class SchoolBrandingSection extends StatelessWidget {
  final SchoolBrandingController controller;

  const SchoolBrandingSection({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.palette_outlined,
                color: AppTheme.accent,
                size: 23,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'School Branding',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Refresh branding',
                onPressed: controller.fetchBranding,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Upload your school logo and banner. Images are securely stored in your connected Google Drive.',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 22),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 560;

              final logoCard = _BrandingImageCard(
                title: 'School Logo',
                subtitle: 'Square image recommended',
                imageBytes: controller.logoBytes,
                isLoadingPreview: controller.isLoadingLogoPreview,
                isUploading: controller.isUploadingLogo,
                previewError: controller.logoPreviewError,
                onUpload: () => controller.pickAndUpload('logo'),
                aspectRatio: 1,
              );

              final bannerCard = _BrandingImageCard(
                title: 'School Banner',
                subtitle: 'Landscape image recommended',
                imageBytes: controller.bannerBytes,
                isLoadingPreview: controller.isLoadingBannerPreview,
                isUploading: controller.isUploadingBanner,
                previewError: controller.bannerPreviewError,
                onUpload: () => controller.pickAndUpload('banner'),
                aspectRatio: 16 / 6,
              );

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: logoCard),
                    const SizedBox(width: 18),
                    Expanded(child: bannerCard),
                  ],
                );
              }

              return Column(
                children: [
                  logoCard,
                  const SizedBox(height: 18),
                  bannerCard,
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              Icon(
                Icons.info_outline,
                size: 16,
                color: AppTheme.textSecondary,
              ),
              SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Allowed formats: JPG, PNG and WEBP. Maximum file size: 5 MB.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          Obx(() {
            final error = controller.errorMessage.value;

            if (error.isEmpty) {
              return const SizedBox.shrink();
            }

            return Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(
                error,
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 13,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _BrandingImageCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Rxn imageBytes;
  final RxBool isLoadingPreview;
  final RxBool isUploading;
  final RxString previewError;
  final VoidCallback onUpload;
  final double aspectRatio;

  const _BrandingImageCard({
    required this.title,
    required this.subtitle,
    required this.imageBytes,
    required this.isLoadingPreview,
    required this.isUploading,
    required this.previewError,
    required this.onUpload,
    required this.aspectRatio,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          AspectRatio(
            aspectRatio: aspectRatio,
            child: Obx(() {
              final bytes = imageBytes.value;

              if (isLoadingPreview.value) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (bytes != null) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.memory(
                    bytes,
                    key: ValueKey(bytes.length),
                    width: double.infinity,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) {
                      return _placeholder(
                        'Unable to display image',
                        Icons.broken_image_outlined,
                      );
                    },
                  ),
                );
              }

              if (previewError.value.isNotEmpty) {
                return _placeholder(
                  'Preview unavailable',
                  Icons.warning_amber_rounded,
                );
              }

              return _placeholder(
                'No image uploaded',
                Icons.image_outlined,
              );
            }),
          ),
          const SizedBox(height: 14),
          Obx(() {
            final uploading = isUploading.value;

            return SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: uploading ? null : onUpload,
                icon: uploading
                    ? const SizedBox(
                        height: 17,
                        width: 17,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.cloud_upload_outlined, size: 18),
                label: Text(uploading ? 'Uploading...' : 'Upload / Replace'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _placeholder(String message, IconData icon) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFEFF3F8),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 32, color: const Color(0xFF94A3B8)),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}

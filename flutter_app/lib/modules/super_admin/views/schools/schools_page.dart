import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';
import '../../bindings/schools/schools_binding.dart';
import '../../controllers/schools/schools_controller.dart';
import '../../models/schools/school_model.dart';
import 'widgets/add_school_dialog.dart';
import 'widgets/school_list_item.dart';

class SchoolsPage extends StatelessWidget {
  const SchoolsPage({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<SchoolsController>()) {
      SchoolsBinding().dependencies();
    }

    final controller = Get.find<SchoolsController>();

    return SchoolsManagementView(controller: controller);
  }
}

class SchoolsManagementView extends StatelessWidget {
  final SchoolsController controller;

  const SchoolsManagementView({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.background,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 24),
            _buildStatistics(),
            const SizedBox(height: 24),
            _buildSchoolList(),
          ],
        ),
      ),
    );
  }

  void _openAddSchoolDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AddSchoolDialog(controller: controller);
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;

        const title = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'School Management',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Manage registered schools and their accounts.',
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        );

        final button = ElevatedButton.icon(
          onPressed: () => _openAddSchoolDialog(context),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add School'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.accent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 15,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );

        if (isMobile) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              title,
              const SizedBox(height: 16),
              button,
            ],
          );
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            title,
            button,
          ],
        );
      },
    );
  }

  Widget _buildStatistics() {
    return Obx(() {
      final total = controller.schools.length;
      final active = controller.schools
          .where((school) => school.status.toLowerCase() == 'active')
          .length;
      final inactive = controller.schools
          .where((school) => school.status.toLowerCase() == 'inactive')
          .length;

      return LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 1000
              ? 3
              : constraints.maxWidth >= 550
                  ? 2
                  : 1;

          return GridView.count(
            crossAxisCount: columns,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: columns == 1 ? 4.0 : 2.2,
            children: [
              _statCard(
                'Total Schools',
                total.toString(),
                Icons.apartment_outlined,
                const Color(0xFF356AE6),
              ),
              _statCard(
                'Active Schools',
                active.toString(),
                Icons.check_circle_outline,
                const Color(0xFF16A36A),
              ),
              _statCard(
                'Inactive Schools',
                inactive.toString(),
                Icons.pause_circle_outline,
                const Color(0xFFE09A32),
              ),
            ],
          );
        },
      );
    });
  }

  Widget _statCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE9EDF4),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSchoolList() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFE9EDF4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Registered Schools',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 600;

              final search = TextField(
                onChanged: controller.updateSearch,
                decoration: InputDecoration(
                  hintText: 'Search school name or code...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: const Color(0xFFF7F8FA),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 14,
                  ),
                ),
              );

              final filter = Obx(() {
                final selectedStatus = controller.selectedStatus.value;

                return DropdownButtonFormField<String>(
                  value: selectedStatus,
                  decoration: InputDecoration(
                    labelText: 'Status',
                    filled: true,
                    fillColor: const Color(0xFFF7F8FA),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'All',
                      child: Text('All Status'),
                    ),
                    DropdownMenuItem(
                      value: 'active',
                      child: Text('Active'),
                    ),
                    DropdownMenuItem(
                      value: 'inactive',
                      child: Text('Inactive'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      controller.updateStatusFilter(value);
                    }
                  },
                );
              });

              if (isMobile) {
                return Column(
                  children: [
                    search,
                    const SizedBox(height: 12),
                    filter,
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: search,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    flex: 1,
                    child: filter,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          Obx(() {
            final isLoading = controller.isLoading.value;
            final error = controller.errorMessage.value;
            final schoolCount = controller.schools.length;

            if (isLoading) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (error.isNotEmpty && schoolCount == 0) {
              return _emptyState(
                Icons.cloud_off_outlined,
                error,
                action: TextButton.icon(
                  onPressed: controller.fetchSchools,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              );
            }

            final schools = controller.filteredSchools;

            if (schools.isEmpty) {
              return _emptyState(
                Icons.apartment_outlined,
                schoolCount == 0
                    ? 'No schools registered yet.'
                    : 'No schools match your search.',
              );
            }

            return _buildSchoolItems(schools);
          }),
        ],
      ),
    );
  }

  Widget _buildSchoolItems(List<SchoolModel> schools) {
    return Column(
      children: schools.map((school) {
        return SchoolListItem(school: school);
      }).toList(),
    );
  }

  Widget _emptyState(
    IconData icon,
    String message, {
    Widget? action,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 35),
        child: Column(
          children: [
            Icon(
              icon,
              size: 42,
              color: AppTheme.textSecondary,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
              ),
            ),
            if (action != null) action,
          ],
        ),
      ),
    );
  }
}

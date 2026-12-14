import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/staff_portal_controllers.dart';

class StaffTransportPage extends StatelessWidget {
  const StaffTransportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<StaffTransportController>()
        ? Get.find<StaffTransportController>()
        : Get.put(StaffTransportController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Obx(() {
        final items = controller.filteredRoutes;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ErpPageHeader(
              title: 'Transport Desk',
              subtitle:
                  'Monitor school bus routes and update operational status.',
              icon: Icons.directions_bus_outlined,
              onRefresh: controller.fetchRoutes,
            ),
            const SizedBox(height: 16),
            if (controller.errorMessage.value.isNotEmpty)
              ErpErrorBanner(
                message: controller.errorMessage.value,
                onRetry: controller.fetchRoutes,
              ),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: ['All', 'Active', 'Maintenance'].map((status) {
                final selected = controller.statusFilter.value == status;
                return ChoiceChip(
                  label: Text(status),
                  selected: selected,
                  onSelected: (_) => controller.statusFilter.value = status,
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            if (controller.isLoading.value && controller.routes.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (items.isEmpty)
              const ErpEmptyState(
                icon: Icons.directions_bus_outlined,
                title: 'No transport routes found',
                subtitle: 'School bus routes added by admin will appear here.',
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final route = items[index];
                  final isActive = route.status == 'Active';
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: (isActive ? Colors.green : Colors.orange)
                                  .withOpacity(0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.directions_bus_rounded,
                              color: isActive ? Colors.green : Colors.orange,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${route.routeName} (${route.vehicleNo})',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Driver: ${route.driverName} (${route.driverPhone}) • Capacity: ${route.capacity}',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Stops: ${route.stops}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              ErpStatusPill(
                                label: route.status,
                                color: isActive ? Colors.green : Colors.orange,
                              ),
                              const SizedBox(height: 8),
                              OutlinedButton(
                                onPressed: controller.isLoading.value
                                    ? null
                                    : () async {
                                        final ok = await controller
                                            .toggleRouteStatus(route);
                                        if (ok && context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Route ${route.routeName} updated.',
                                              ),
                                            ),
                                          );
                                        }
                                      },
                                child: Text(
                                  isActive
                                      ? 'Mark Maintenance'
                                      : 'Mark Active',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        );
      }),
    );
  }
}

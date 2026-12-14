import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/transport_controller.dart';

class TransportPage extends StatelessWidget {
  const TransportPage({super.key});

  Future<void> _openCreateDialog(
    BuildContext context,
    TransportController controller,
  ) async {
    final formKey = GlobalKey<FormState>();
    final routeCtrl = TextEditingController();
    final vehicleCtrl = TextEditingController();
    final driverCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final stopsCtrl = TextEditingController();
    final capCtrl = TextEditingController(text: '40');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Transport Route'),
        content: SizedBox(
          width: 440,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: routeCtrl,
                  decoration: const InputDecoration(labelText: 'Route Name *'),
                  validator: (v) =>
                      (v == null || v.trim().length < 2) ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: vehicleCtrl,
                  decoration: const InputDecoration(labelText: 'Vehicle No *'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: driverCtrl,
                  decoration: const InputDecoration(labelText: 'Driver Name *'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: phoneCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Driver Phone *'),
                  validator: (v) =>
                      (v == null || v.trim().length < 7) ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: stopsCtrl,
                  decoration: const InputDecoration(labelText: 'Stops *'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: capCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Capacity'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!(formKey.currentState?.validate() ?? false)) return;
              final ok = await controller.createRoute({
                'routeName': routeCtrl.text.trim(),
                'vehicleNo': vehicleCtrl.text.trim(),
                'driverName': driverCtrl.text.trim(),
                'driverPhone': phoneCtrl.text.trim(),
                'stops': stopsCtrl.text.trim(),
                'capacity': int.tryParse(capCtrl.text.trim()) ?? 40,
              });
              if (ok && ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save Route'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<TransportController>()
        ? Get.find<TransportController>()
        : Get.put(TransportController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'Transport',
            subtitle: 'Manage school buses, routes, stops, and driver details.',
            icon: Icons.directions_bus_outlined,
            onRefresh: controller.fetchRoutes,
            actionLabel: 'Add Route',
            onAction: () => _openCreateDialog(context, controller),
          ),
          const SizedBox(height: 18),
          Obx(() {
            if (controller.errorMessage.value.isNotEmpty) {
              return ErpErrorBanner(
                message: controller.errorMessage.value,
                onRetry: controller.fetchRoutes,
              );
            }
            if (controller.isLoading.value && controller.items.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                ),
              );
            }
            if (controller.items.isEmpty) {
              return const ErpEmptyState(
                icon: Icons.directions_bus_outlined,
                title: 'No transport routes added yet',
                subtitle: 'Click Add Route to register school buses and drivers.',
              );
            }

            return Card(
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('ROUTE')),
                    DataColumn(label: Text('VEHICLE')),
                    DataColumn(label: Text('DRIVER')),
                    DataColumn(label: Text('PHONE')),
                    DataColumn(label: Text('STOPS')),
                    DataColumn(label: Text('STATUS')),
                    DataColumn(label: Text('ACTION')),
                  ],
                  rows: controller.items
                      .map((r) => DataRow(cells: [
                            DataCell(Text(r.routeName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600))),
                            DataCell(Text(r.vehicleNo)),
                            DataCell(Text(r.driverName)),
                            DataCell(Text(r.driverPhone)),
                            DataCell(Text(r.stops)),
                            DataCell(ErpStatusPill(
                              label: r.status,
                              color: r.status == 'Active'
                                  ? Colors.green
                                  : Colors.orange,
                            )),
                            DataCell(IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.red),
                              onPressed: () => controller.deleteRoute(r.id),
                            )),
                          ]))
                      .toList(),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

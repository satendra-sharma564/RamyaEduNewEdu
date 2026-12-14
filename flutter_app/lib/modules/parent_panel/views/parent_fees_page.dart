import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/parent_portal_controllers.dart';

class ParentFeesPage extends StatelessWidget {
  const ParentFeesPage({super.key});

  Color _statusColor(String status) {
    switch (status) {
      case 'Paid':
        return Colors.green;
      case 'Partial':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ParentPortalFeesController>()
        ? Get.find<ParentPortalFeesController>()
        : Get.put(ParentPortalFeesController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'Fee Invoices',
            subtitle: 'Check fee dues, due dates, paid totals & receipt numbers.',
            icon: Icons.payments_outlined,
            onRefresh: controller.fetchFees,
          ),
          const SizedBox(height: 18),
          Obx(() {
            if (controller.errorMessage.value.isNotEmpty) {
              return ErpErrorBanner(
                message: controller.errorMessage.value,
                onRetry: controller.fetchFees,
              );
            }
            if (controller.isLoading.value && controller.fees.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                ),
              );
            }
            if (controller.fees.isEmpty) {
              return const ErpEmptyState(
                icon: Icons.payments_outlined,
                title: 'No fee invoices assigned',
                subtitle: 'Invoices created by School Admin will appear here.',
              );
            }

            return Card(
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('FEE TITLE')),
                    DataColumn(label: Text('AMOUNT')),
                    DataColumn(label: Text('PAID')),
                    DataColumn(label: Text('BALANCE')),
                    DataColumn(label: Text('DUE DATE')),
                    DataColumn(label: Text('RECEIPT')),
                    DataColumn(label: Text('STATUS')),
                  ],
                  rows: controller.fees.map((f) {
                    return DataRow(
                      cells: [
                        DataCell(Text(
                          f.feeTitle,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        )),
                        DataCell(Text('₹${f.amount.toStringAsFixed(0)}')),
                        DataCell(Text('₹${f.paidAmount.toStringAsFixed(0)}')),
                        DataCell(Text('₹${f.balance.toStringAsFixed(0)}')),
                        DataCell(Text(f.dueDate)),
                        DataCell(
                          Text(f.receiptNo.isEmpty ? '-' : f.receiptNo),
                        ),
                        DataCell(
                          ErpStatusPill(
                            label: f.status,
                            color: _statusColor(f.status),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

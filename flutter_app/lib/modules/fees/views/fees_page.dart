import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/fees_controller.dart';
import '../models/fee_invoice_model.dart';

class FeesPage extends StatelessWidget {
  const FeesPage({super.key});

  Future<void> _openCreateDialog(
    BuildContext context,
    FeesController controller,
  ) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final admCtrl = TextEditingController();
    final titleCtrl = TextEditingController(text: 'Tuition Fee');
    final amtCtrl = TextEditingController();
    final dueCtrl = TextEditingController(
      text: DateTime.now()
          .add(const Duration(days: 15))
          .toIso8601String()
          .split('T')
          .first,
    );

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Fee Invoice'),
        content: SizedBox(
          width: 440,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Student Name *'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: admCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Admission No *'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Fee Title *'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: amtCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Amount (₹) *'),
                  validator: (v) =>
                      (double.tryParse(v ?? '') ?? 0) <= 0 ? 'Valid amount' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: dueCtrl,
                  decoration: const InputDecoration(labelText: 'Due Date *'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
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
              final ok = await controller.createFee({
                'studentName': nameCtrl.text.trim(),
                'admissionNo': admCtrl.text.trim(),
                'feeTitle': titleCtrl.text.trim(),
                'amount': double.parse(amtCtrl.text.trim()),
                'dueDate': dueCtrl.text.trim(),
              });
              if (ok && ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Create Invoice'),
          ),
        ],
      ),
    );
  }

  Future<void> _openPayDialog(
    BuildContext context,
    FeesController controller,
    FeeInvoiceModel fee,
  ) async {
    final amtCtrl = TextEditingController(text: fee.balance.toStringAsFixed(0));
    String method = 'Cash';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text('Collect Payment — ${fee.studentName}'),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Balance due: ₹${fee.balance.toStringAsFixed(0)}'),
                const SizedBox(height: 12),
                TextFormField(
                  controller: amtCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Payment Amount (₹)'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: method,
                  decoration:
                      const InputDecoration(labelText: 'Payment Method'),
                  items: const [
                    DropdownMenuItem(value: 'Cash', child: Text('Cash')),
                    DropdownMenuItem(value: 'UPI', child: Text('UPI')),
                    DropdownMenuItem(
                        value: 'Bank Transfer', child: Text('Bank Transfer')),
                    DropdownMenuItem(value: 'Card', child: Text('Card')),
                    DropdownMenuItem(value: 'Cheque', child: Text('Cheque')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => method = v);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final val = double.tryParse(amtCtrl.text.trim()) ?? 0;
                if (val <= 0) return;
                final ok = await controller.collectPayment(fee.id, val, method);
                if (ok && ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Record Payment'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<FeesController>()
        ? Get.find<FeesController>()
        : Get.put(FeesController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'Fees & Payments',
            subtitle: 'Track invoices, collect student payments, and generate receipts.',
            icon: Icons.payments_outlined,
            onRefresh: controller.fetchFees,
            actionLabel: 'Create Invoice',
            onAction: () => _openCreateDialog(context, controller),
          ),
          const SizedBox(height: 18),
          Obx(() => Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  _statChip('Invoices', controller.items.length.toString(),
                      Colors.blue),
                  _statChip(
                      'Collected',
                      '₹${controller.totalCollected.toStringAsFixed(0)}',
                      Colors.green),
                  _statChip(
                      'Pending',
                      '₹${controller.totalPending.toStringAsFixed(0)}',
                      Colors.orange),
                  ...['All', 'Pending', 'Partial', 'Paid'].map(
                    (f) => ChoiceChip(
                      label: Text(f),
                      selected: controller.statusFilter.value == f,
                      onSelected: (_) => controller.statusFilter.value = f,
                    ),
                  ),
                ],
              )),
          const SizedBox(height: 18),
          Obx(() {
            if (controller.errorMessage.value.isNotEmpty) {
              return ErpErrorBanner(
                message: controller.errorMessage.value,
                onRetry: controller.fetchFees,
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
            final list = controller.filteredItems;
            if (list.isEmpty) {
              return const ErpEmptyState(
                icon: Icons.payments_outlined,
                title: 'No fee invoices yet',
                subtitle: 'Click Create Invoice to assign student fees.',
              );
            }

            return Card(
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('STUDENT')),
                    DataColumn(label: Text('FEE TITLE')),
                    DataColumn(label: Text('TOTAL')),
                    DataColumn(label: Text('PAID')),
                    DataColumn(label: Text('DUE DATE')),
                    DataColumn(label: Text('RECEIPT')),
                    DataColumn(label: Text('STATUS')),
                    DataColumn(label: Text('ACTIONS')),
                  ],
                  rows: list
                      .map((f) => DataRow(cells: [
                            DataCell(Text('${f.studentName} (${f.admissionNo})')),
                            DataCell(Text(f.feeTitle)),
                            DataCell(Text('₹${f.amount.toStringAsFixed(0)}')),
                            DataCell(
                                Text('₹${f.paidAmount.toStringAsFixed(0)}')),
                            DataCell(Text(f.dueDate)),
                            DataCell(
                                Text(f.receiptNo.isEmpty ? '-' : f.receiptNo)),
                            DataCell(ErpStatusPill(
                              label: f.status,
                              color: f.status == 'Paid'
                                  ? Colors.green
                                  : f.status == 'Partial'
                                      ? Colors.blue
                                      : Colors.orange,
                            )),
                            DataCell(Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (f.balance > 0)
                                  TextButton(
                                    onPressed: () => _openPayDialog(
                                        context, controller, f),
                                    child: const Text('Collect'),
                                  ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      color: Colors.red),
                                  onPressed: () => controller.deleteFee(f.id),
                                ),
                              ],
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

  Widget _statChip(String label, String val, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$label: $val',
        style: TextStyle(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}

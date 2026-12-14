import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/super_admin/controllers/payments_controller.dart';
import 'package:ramyaedu_app/modules/super_admin/controllers/schools/schools_controller.dart';
import 'package:ramyaedu_app/modules/super_admin/models/schools/school_model.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';

class PaymentsPage extends StatelessWidget {
  const PaymentsPage({super.key});

  Color _statusColor(String status) {
    switch (status) {
      case 'Paid':
        return Colors.green;
      case 'Pending':
        return Colors.orange;
      case 'Refunded':
        return Colors.blueGrey;
      default:
        return Colors.red;
    }
  }

  Future<void> _openCreateDialog(
    BuildContext context,
    PaymentsController controller,
  ) async {
    final formKey = GlobalKey<FormState>();
    final List<SchoolModel> schools = Get.isRegistered<SchoolsController>()
        ? Get.find<SchoolsController>().schools.toList()
        : const <SchoolModel>[];
    final schoolIdCtrl = TextEditingController(
      text: schools.isNotEmpty ? schools.first.schoolCode : '',
    );
    final schoolNameCtrl = TextEditingController(
      text: schools.isNotEmpty ? schools.first.schoolName : '',
    );
    final planCtrl = TextEditingController(text: 'Annual Base Package');
    final amountCtrl = TextEditingController();
    final refCtrl = TextEditingController();
    String method = 'Razorpay';
    String status = 'Paid';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Record School Payment'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (schools.isNotEmpty) ...[
                      DropdownButtonFormField<String>(
                        value: schoolIdCtrl.text.isEmpty
                            ? null
                            : schoolIdCtrl.text,
                        decoration:
                            const InputDecoration(labelText: 'Select School'),
                        items: schools
                            .map((s) => DropdownMenuItem<String>(
                                  value: s.schoolCode,
                                  child: Text(
                                    '${s.schoolName} (${s.schoolCode})',
                                  ),
                                ))
                            .toList(),
                        onChanged: (code) {
                          final match = schools
                              .firstWhereOrNull((s) => s.schoolCode == code);
                          if (match != null) {
                            setState(() {
                              schoolIdCtrl.text = match.schoolCode;
                              schoolNameCtrl.text = match.schoolName;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 10),
                    ],
                    TextFormField(
                      controller: schoolIdCtrl,
                      decoration:
                          const InputDecoration(labelText: 'School Code *'),
                      validator: (v) =>
                          (v == null || v.trim().length < 2) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: schoolNameCtrl,
                      decoration:
                          const InputDecoration(labelText: 'School Name *'),
                      validator: (v) =>
                          (v == null || v.trim().length < 2) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: planCtrl,
                      decoration: const InputDecoration(labelText: 'Plan *'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: amountCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Amount (INR) *',
                            ),
                            validator: (v) {
                              final n = double.tryParse((v ?? '').trim());
                              return (n == null || n < 0)
                                  ? 'Enter valid amount'
                                  : null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: method,
                            decoration:
                                const InputDecoration(labelText: 'Method'),
                            items: const [
                              'Razorpay',
                              'UPI',
                              'Bank Transfer',
                              'Card',
                              'Cash',
                            ]
                                .map((m) =>
                                    DropdownMenuItem(value: m, child: Text(m)))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => method = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: refCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Transaction / Reference No',
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: const ['Paid', 'Pending', 'Failed', 'Refunded']
                          .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => status = v);
                      },
                    ),
                  ],
                ),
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
                final ok = await controller.recordPayment({
                  'schoolId': schoolIdCtrl.text.trim().toUpperCase(),
                  'schoolName': schoolNameCtrl.text.trim(),
                  'planName': planCtrl.text.trim(),
                  'amount': double.parse(amountCtrl.text.trim()),
                  'currency': 'INR',
                  'paymentMethod': method,
                  'referenceNo': refCtrl.text.trim(),
                  'status': status,
                });
                if (ok && ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save Payment'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<PaymentsController>()
        ? Get.find<PaymentsController>()
        : Get.put(PaymentsController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'Payment Management',
            subtitle:
                'Track school subscription payments, pending invoices, refunds & references.',
            icon: Icons.payments_outlined,
            onRefresh: controller.fetchPayments,
            actionLabel: 'Record Payment',
            onAction: () => _openCreateDialog(context, controller),
          ),
          const SizedBox(height: 16),
          Obx(
            () => Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ErpStatusPill(
                  label: 'Revenue: ₹${controller.totalPaid.toStringAsFixed(0)}',
                  color: Colors.green,
                ),
                ErpStatusPill(
                  label:
                      'Pending: ₹${controller.totalPending.toStringAsFixed(0)}',
                  color: Colors.orange,
                ),
                ...const ['All', 'Paid', 'Pending', 'Failed', 'Refunded'].map(
                  (f) => ChoiceChip(
                    label: Text(f),
                    selected: controller.statusFilter.value == f,
                    onSelected: (_) => controller.statusFilter.value = f,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Obx(() {
            if (controller.errorMessage.value.isNotEmpty) {
              return ErpErrorBanner(
                message: controller.errorMessage.value,
                onRetry: controller.fetchPayments,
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
            final rows = controller.filteredItems;
            if (rows.isEmpty) {
              return const ErpEmptyState(
                icon: Icons.payments_outlined,
                title: 'No payment transactions yet',
                subtitle:
                    'Click Record Payment to log school subscription billing.',
              );
            }

            return Card(
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('SCHOOL')),
                    DataColumn(label: Text('PLAN')),
                    DataColumn(label: Text('AMOUNT')),
                    DataColumn(label: Text('METHOD')),
                    DataColumn(label: Text('REFERENCE')),
                    DataColumn(label: Text('STATUS')),
                    DataColumn(label: Text('ACTIONS')),
                  ],
                  rows: rows.map((p) {
                    return DataRow(
                      cells: [
                        DataCell(Text(
                          '${p.schoolName} (${p.schoolId})',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        )),
                        DataCell(Text(p.planName)),
                        DataCell(
                          Text('${p.currency} ${p.amount.toStringAsFixed(0)}'),
                        ),
                        DataCell(Text(p.paymentMethod)),
                        DataCell(
                          Text(p.referenceNo.isEmpty ? '-' : p.referenceNo),
                        ),
                        DataCell(
                          ErpStatusPill(
                            label: p.status,
                            color: _statusColor(p.status),
                          ),
                        ),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (p.status == 'Pending')
                                TextButton(
                                  onPressed: () =>
                                      controller.updateStatus(p.id, 'Paid'),
                                  child: const Text('Mark Paid'),
                                ),
                              if (p.status == 'Paid')
                                TextButton(
                                  onPressed: () =>
                                      controller.updateStatus(p.id, 'Refunded'),
                                  child: const Text('Refund'),
                                ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                                onPressed: () async {
                                  final ok = await showErpDeleteDialog(
                                    context: context,
                                    title: 'Delete Payment',
                                    message:
                                        'Remove payment record for ${p.schoolName}?',
                                  );
                                  if (ok) await controller.deletePayment(p.id);
                                },
                              ),
                            ],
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

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/modules/fees/models/fee_invoice_model.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/staff_portal_controllers.dart';

class StaffFeesPage extends StatelessWidget {
  const StaffFeesPage({super.key});

  Future<void> _showCollectDialog(
    BuildContext context,
    StaffFeesController controller,
    FeeInvoiceModel invoice,
  ) async {
    final amountCtrl = TextEditingController(
      text: invoice.balance.toStringAsFixed(0),
    );
    String method = 'Cash';
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text('Collect Payment — ${invoice.studentName}'),
          content: SizedBox(
            width: 380,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${invoice.feeTitle} • Balance due: ₹${invoice.balance.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: amountCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration:
                        const InputDecoration(labelText: 'Amount Paid (₹) *'),
                    validator: (v) {
                      final val = double.tryParse(v ?? '');
                      if (val == null || val <= 0) {
                        return 'Enter positive amount';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: method,
                    decoration:
                        const InputDecoration(labelText: 'Payment Method'),
                    items: const [
                      'Cash',
                      'UPI',
                      'Bank Transfer',
                      'Card',
                      'Cheque',
                    ]
                        .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setLocal(() => method = v);
                    },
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
                if (!formKey.currentState!.validate()) return;
                final ok = await controller.collectPayment(
                  feeId: invoice.id,
                  amountPaid: double.parse(amountCtrl.text.trim()),
                  paymentMethod: method,
                );
                if (ok && ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Record Receipt'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<StaffFeesController>()
        ? Get.find<StaffFeesController>()
        : Get.put(StaffFeesController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Obx(() {
        final items = controller.filteredInvoices;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ErpPageHeader(
              title: 'Fee Counter',
              subtitle:
                  'View school fee invoices and record Cash/UPI counter payments.',
              icon: Icons.payments_outlined,
              onRefresh: controller.fetchInvoices,
            ),
            const SizedBox(height: 16),
            if (controller.errorMessage.value.isNotEmpty)
              ErpErrorBanner(
                message: controller.errorMessage.value,
                onRetry: controller.fetchInvoices,
              ),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 300,
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search student, admission no, or fee...',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (v) => controller.searchQuery.value = v,
                  ),
                ),
                ...['All', 'Unpaid', 'Paid'].map((filter) {
                  return ChoiceChip(
                    label: Text(filter),
                    selected: controller.statusFilter.value == filter,
                    onSelected: (_) => controller.statusFilter.value = filter,
                  );
                }),
              ],
            ),
            const SizedBox(height: 16),
            if (controller.isLoading.value && controller.invoices.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (items.isEmpty)
              const ErpEmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'No fee invoices found',
                subtitle: 'Matching school fee records will appear here.',
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final inv = items[index];
                  final isPaid = inv.status == 'Paid';
                  final pillColor = isPaid
                      ? Colors.green
                      : inv.status == 'Partial'
                          ? Colors.orange
                          : Colors.red;

                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${inv.studentName} (${inv.admissionNo})',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${inv.feeTitle} • Total: ₹${inv.amount.toStringAsFixed(0)} • Paid: ₹${inv.paidAmount.toStringAsFixed(0)} • Balance: ₹${inv.balance.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Due: ${inv.dueDate}${inv.receiptNo.isNotEmpty ? ' • Receipt: ${inv.receiptNo}' : ''}',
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
                              ErpStatusPill(label: inv.status, color: pillColor),
                              if (!isPaid) ...[
                                const SizedBox(height: 8),
                                ElevatedButton(
                                  onPressed: () => _showCollectDialog(
                                    context,
                                    controller,
                                    inv,
                                  ),
                                  child: const Text('Collect Fee'),
                                ),
                              ],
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

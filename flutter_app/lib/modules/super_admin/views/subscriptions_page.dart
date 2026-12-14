import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/super_admin/controllers/schools/schools_controller.dart';
import 'package:ramyaedu_app/modules/super_admin/controllers/subscriptions_controller.dart';
import 'package:ramyaedu_app/modules/super_admin/models/schools/school_model.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';

class SubscriptionsPage extends StatelessWidget {
  const SubscriptionsPage({super.key});

  Color _statusColor(String status) {
    switch (status) {
      case 'Active':
        return Colors.green;
      case 'Trial':
        return Colors.blue;
      case 'Cancelled':
        return Colors.grey;
      default:
        return Colors.red;
    }
  }

  Future<void> _openCreateDialog(
    BuildContext context,
    SubscriptionsController controller,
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
    final now = DateTime.now();
    final startCtrl = TextEditingController(
      text: now.toIso8601String().split('T').first,
    );
    final expiryCtrl = TextEditingController(
      text: DateTime(now.year + 1, now.month, now.day)
          .toIso8601String()
          .split('T')
          .first,
    );
    final notesCtrl = TextEditingController();
    String billingCycle = 'Annual';
    String status = 'Active';
    bool autoRenew = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Assign School Subscription'),
          content: SizedBox(
            width: 480,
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
                      decoration:
                          const InputDecoration(labelText: 'Plan Name *'),
                      validator: (v) =>
                          (v == null || v.trim().length < 2) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: amountCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Agreed Amount (INR) *',
                              hintText: 'Enter agreed amount',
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
                            value: billingCycle,
                            decoration:
                                const InputDecoration(labelText: 'Cycle'),
                            items: const ['Annual', 'Quarterly', 'Monthly', 'Custom']
                                .map((c) =>
                                    DropdownMenuItem(value: c, child: Text(c)))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => billingCycle = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: startCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Start Date (YYYY-MM-DD) *',
                            ),
                            validator: (v) => (v == null || v.trim().length < 8)
                                ? 'Required'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: expiryCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Expiry Date (YYYY-MM-DD) *',
                            ),
                            validator: (v) => (v == null || v.trim().length < 8)
                                ? 'Required'
                                : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: const ['Active', 'Trial', 'Expired', 'Cancelled']
                          .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => status = v);
                      },
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Auto-Renew Enabled'),
                      value: autoRenew,
                      onChanged: (v) => setState(() => autoRenew = v),
                    ),
                    TextFormField(
                      controller: notesCtrl,
                      decoration: const InputDecoration(labelText: 'Notes'),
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
                final ok = await controller.createSubscription({
                  'schoolId': schoolIdCtrl.text.trim().toUpperCase(),
                  'schoolName': schoolNameCtrl.text.trim(),
                  'planName': planCtrl.text.trim(),
                  'amount': double.parse(amountCtrl.text.trim()),
                  'currency': 'INR',
                  'billingCycle': billingCycle,
                  'startDate': startCtrl.text.trim(),
                  'expiryDate': expiryCtrl.text.trim(),
                  'status': status,
                  'autoRenew': autoRenew,
                  'notes': notesCtrl.text.trim(),
                });
                if (ok && ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Create Subscription'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<SubscriptionsController>()
        ? Get.find<SubscriptionsController>()
        : Get.put(SubscriptionsController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'Subscription Management',
            subtitle:
                'Manage school plans, billing cycles, renewal terms, and subscription statuses.',
            icon: Icons.subscriptions_outlined,
            onRefresh: controller.fetchSubscriptions,
            actionLabel: 'Assign Subscription',
            onAction: () => _openCreateDialog(context, controller),
          ),
          const SizedBox(height: 16),
          Obx(
            () => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: const ['All', 'Active', 'Trial', 'Expired', 'Cancelled']
                  .map(
                    (f) => ChoiceChip(
                      label: Text(f),
                      selected: controller.statusFilter.value == f,
                      onSelected: (_) => controller.statusFilter.value = f,
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),
          Obx(() {
            if (controller.errorMessage.value.isNotEmpty) {
              return ErpErrorBanner(
                message: controller.errorMessage.value,
                onRetry: controller.fetchSubscriptions,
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
                icon: Icons.subscriptions_outlined,
                title: 'No subscriptions found',
                subtitle:
                    'Click Assign Subscription to create a subscription record for a registered school.',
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
                    DataColumn(label: Text('CYCLE')),
                    DataColumn(label: Text('AGREED AMOUNT')),
                    DataColumn(label: Text('TERM')),
                    DataColumn(label: Text('STATUS')),
                    DataColumn(label: Text('ACTIONS')),
                  ],
                  rows: rows.map((sub) {
                    return DataRow(
                      cells: [
                        DataCell(Text(
                          '${sub.schoolName} (${sub.schoolId})',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        )),
                        DataCell(Text(sub.planName)),
                        DataCell(Text(sub.billingCycle)),
                        DataCell(
                          Text('${sub.currency} ${sub.amount.toStringAsFixed(0)}'),
                        ),
                        DataCell(Text('${sub.startDate} -> ${sub.expiryDate}')),
                        DataCell(
                          ErpStatusPill(
                            label: sub.status,
                            color: _statusColor(sub.status),
                          ),
                        ),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (sub.status != 'Active')
                                TextButton(
                                  onPressed: () =>
                                      controller.updateStatus(sub.id, 'Active'),
                                  child: const Text('Activate'),
                                ),
                              if (sub.status == 'Active')
                                TextButton(
                                  onPressed: () => controller.updateStatus(
                                    sub.id,
                                    'Cancelled',
                                  ),
                                  child: const Text('Cancel'),
                                ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                                onPressed: () async {
                                  final ok = await showErpDeleteDialog(
                                    context: context,
                                    title: 'Delete Subscription',
                                    message:
                                        'Delete subscription record for ${sub.schoolName}?',
                                  );
                                  if (ok) {
                                    await controller.deleteSubscription(sub.id);
                                  }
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

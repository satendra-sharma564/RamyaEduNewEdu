import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/modules/super_admin/controllers/licenses_controller.dart';
import 'package:ramyaedu_app/modules/super_admin/controllers/schools/schools_controller.dart';
import 'package:ramyaedu_app/modules/super_admin/models/schools/school_model.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';

class LicensesPage extends StatelessWidget {
  const LicensesPage({super.key});

  Color _statusColor(String status) {
    switch (status) {
      case 'Active':
        return Colors.green;
      case 'Suspended':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  Future<void> _openIssueDialog(
    BuildContext context,
    LicensesController controller,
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
    final expiryCtrl = TextEditingController(
      text: DateTime(
        DateTime.now().year + 1,
        DateTime.now().month,
        DateTime.now().day,
      ).toIso8601String().split('T').first,
    );
    final maxHostsCtrl = TextEditingController(text: '1');
    final notesCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Issue School License Key'),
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
                          (v == null || v.trim().length < 2) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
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
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: maxHostsCtrl,
                            keyboardType: TextInputType.number,
                            decoration:
                                const InputDecoration(labelText: 'Max Hosts'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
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
                final ok = await controller.issueLicense({
                  'schoolId': schoolIdCtrl.text.trim().toUpperCase(),
                  'schoolName': schoolNameCtrl.text.trim(),
                  'planName': planCtrl.text.trim(),
                  'expiryDate': expiryCtrl.text.trim(),
                  'maxHosts': int.tryParse(maxHostsCtrl.text.trim()) ?? 1,
                  'status': 'Active',
                  'notes': notesCtrl.text.trim(),
                });
                if (ok && ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Generate & Issue'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<LicensesController>()
        ? Get.find<LicensesController>()
        : Get.put(LicensesController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'License Management',
            subtitle:
                'Issue, activate, suspend, or revoke school licenses and host allowances.',
            icon: Icons.verified_user_outlined,
            onRefresh: controller.fetchLicenses,
            actionLabel: 'Issue License',
            onAction: () => _openIssueDialog(context, controller),
          ),
          const SizedBox(height: 16),
          Obx(
            () => Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  const ['All', 'Active', 'Suspended', 'Expired', 'Revoked']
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
                onRetry: controller.fetchLicenses,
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
                icon: Icons.verified_user_outlined,
                title: 'No licenses issued yet',
                subtitle:
                    'Click Issue License to generate a unique license key for a registered school.',
              );
            }

            return Card(
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('LICENSE KEY')),
                    DataColumn(label: Text('SCHOOL')),
                    DataColumn(label: Text('PLAN')),
                    DataColumn(label: Text('MAX HOSTS')),
                    DataColumn(label: Text('EXPIRY')),
                    DataColumn(label: Text('STATUS')),
                    DataColumn(label: Text('ACTIONS')),
                  ],
                  rows: rows.map((lic) {
                    return DataRow(
                      cells: [
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SelectableText(
                                lic.licenseKey,
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Copy Key',
                                icon: const Icon(Icons.copy_outlined, size: 16),
                                onPressed: () {
                                  Clipboard.setData(
                                    ClipboardData(text: lic.licenseKey),
                                  );
                                  Get.snackbar(
                                    'Copied',
                                    'License key copied to clipboard.',
                                    snackPosition: SnackPosition.BOTTOM,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        DataCell(Text('${lic.schoolName} (${lic.schoolId})')),
                        DataCell(Text(lic.planName)),
                        DataCell(Text(lic.maxHosts.toString())),
                        DataCell(Text(lic.expiryDate)),
                        DataCell(
                          ErpStatusPill(
                            label: lic.status,
                            color: _statusColor(lic.status),
                          ),
                        ),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (lic.status == 'Active')
                                TextButton(
                                  onPressed: () => controller.updateStatus(
                                    lic.id,
                                    'Suspended',
                                  ),
                                  child: const Text('Suspend'),
                                ),
                              if (lic.status != 'Active')
                                TextButton(
                                  onPressed: () =>
                                      controller.updateStatus(lic.id, 'Active'),
                                  child: const Text('Reactivate'),
                                ),
                              if (lic.status != 'Revoked')
                                TextButton(
                                  onPressed: () => controller.updateStatus(
                                    lic.id,
                                    'Revoked',
                                  ),
                                  child: const Text('Revoke'),
                                ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                                onPressed: () async {
                                  final ok = await showErpDeleteDialog(
                                    context: context,
                                    title: 'Delete License',
                                    message:
                                        'Delete license ${lic.licenseKey}?',
                                  );
                                  if (ok) {
                                    await controller.deleteLicense(lic.id);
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

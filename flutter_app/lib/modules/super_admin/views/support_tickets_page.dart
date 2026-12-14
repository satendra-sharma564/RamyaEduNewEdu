import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/modules/super_admin/controllers/schools/schools_controller.dart';
import 'package:ramyaedu_app/modules/super_admin/controllers/support_tickets_controller.dart';
import 'package:ramyaedu_app/modules/super_admin/models/schools/school_model.dart';
import 'package:ramyaedu_app/modules/super_admin/models/support_ticket_model.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';

class SupportTicketsPage extends StatelessWidget {
  const SupportTicketsPage({super.key});

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'Critical':
      case 'High':
        return Colors.red;
      case 'Medium':
        return Colors.orange;
      default:
        return Colors.blueGrey;
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Resolved':
      case 'Closed':
        return Colors.green;
      case 'In Progress':
        return AppTheme.primary;
      default:
        return Colors.orange;
    }
  }

  Future<void> _openCreateDialog(
    BuildContext context,
    SupportTicketsController controller,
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
    final subjectCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String category = 'Technical';
    String priority = 'Medium';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Create Support Ticket'),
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
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: category,
                            decoration:
                                const InputDecoration(labelText: 'Category'),
                            items: const [
                              'Technical',
                              'Billing',
                              'Google Drive',
                              'Licensing',
                              'General',
                            ]
                                .map((c) =>
                                    DropdownMenuItem(value: c, child: Text(c)))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => category = v);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: priority,
                            decoration:
                                const InputDecoration(labelText: 'Priority'),
                            items: const ['Low', 'Medium', 'High', 'Critical']
                                .map((p) =>
                                    DropdownMenuItem(value: p, child: Text(p)))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => priority = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: subjectCtrl,
                      decoration: const InputDecoration(labelText: 'Subject *'),
                      validator: (v) =>
                          (v == null || v.trim().length < 3) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: descCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Description *',
                        alignLabelWithHint: true,
                      ),
                      validator: (v) =>
                          (v == null || v.trim().length < 4) ? 'Required' : null,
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
                final ok = await controller.createTicket({
                  'schoolId': schoolIdCtrl.text.trim().toUpperCase(),
                  'schoolName': schoolNameCtrl.text.trim(),
                  'subject': subjectCtrl.text.trim(),
                  'description': descCtrl.text.trim(),
                  'category': category,
                  'priority': priority,
                  'status': 'Open',
                });
                if (ok && ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Create Ticket'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openResolveDialog(
    BuildContext context,
    SupportTicketsController controller,
    SupportTicketModel ticket,
  ) async {
    final noteCtrl = TextEditingController(text: ticket.resolutionNote);
    String nextStatus =
        ticket.status == 'Open' ? 'In Progress' : 'Resolved';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text('Update Ticket: ${ticket.subject}'),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: nextStatus,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: const ['Open', 'In Progress', 'Resolved', 'Closed']
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => nextStatus = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noteCtrl,
                  maxLines: 3,
                  decoration:
                      const InputDecoration(labelText: 'Resolution Note'),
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
                await controller.updateTicket(
                  ticket.id,
                  nextStatus,
                  resolutionNote: noteCtrl.text.trim(),
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save Update'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<SupportTicketsController>()
        ? Get.find<SupportTicketsController>()
        : Get.put(SupportTicketsController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'Support Tickets',
            subtitle:
                'Track and resolve technical, billing, and licensing support requests from schools.',
            icon: Icons.support_agent_outlined,
            onRefresh: controller.fetchTickets,
            actionLabel: 'New Ticket',
            onAction: () => _openCreateDialog(context, controller),
          ),
          const SizedBox(height: 16),
          Obx(
            () => Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  const ['All', 'Open', 'In Progress', 'Resolved', 'Closed']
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
                onRetry: controller.fetchTickets,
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
                icon: Icons.support_agent_outlined,
                title: 'No support tickets found',
                subtitle:
                    'Click New Ticket to log a school support request or adjust your filter.',
              );
            }

            return Column(
              children: rows.map((ticket) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ticket.subject,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      ErpStatusPill(
                                        label: ticket.status,
                                        color: _statusColor(ticket.status),
                                      ),
                                      ErpStatusPill(
                                        label: ticket.priority,
                                        color: _priorityColor(ticket.priority),
                                      ),
                                      ErpStatusPill(
                                        label:
                                            '${ticket.schoolName} (${ticket.schoolId})',
                                        color: Colors.indigo,
                                      ),
                                      ErpStatusPill(
                                        label: ticket.category,
                                        color: Colors.teal,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () => _openResolveDialog(
                                context,
                                controller,
                                ticket,
                              ),
                              child: const Text('Update'),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () async {
                                final ok = await showErpDeleteDialog(
                                  context: context,
                                  title: 'Delete Ticket',
                                  message:
                                      'Remove ticket "${ticket.subject}"?',
                                );
                                if (ok) {
                                  await controller.deleteTicket(ticket.id);
                                }
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          ticket.description,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        if (ticket.resolutionNote.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Resolution: ${ticket.resolutionNote}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          }),
        ],
      ),
    );
  }
}

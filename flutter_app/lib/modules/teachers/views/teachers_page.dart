import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/teachers_controller.dart';
import '../models/staff_member_model.dart';

class TeachersPage extends StatelessWidget {
  const TeachersPage({super.key});

  Future<void> _openFormDialog(
    BuildContext context,
    TeachersController controller, {
    StaffMemberModel? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final empCtrl = TextEditingController(text: existing?.employeeId ?? '');
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final deptCtrl =
        TextEditingController(text: existing?.subjectOrDepartment ?? '');
    final qualCtrl = TextEditingController(text: existing?.qualification ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final emailCtrl = TextEditingController(text: existing?.email ?? '');
    final passwordCtrl = TextEditingController();
    String roleCategory = existing?.roleCategory ?? 'Teacher';
    String status = existing?.status ?? 'Active';
    bool createLogin = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(
              existing == null ? 'Add Teacher / Staff' : 'Edit Teacher / Staff'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: empCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Employee ID *'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: nameCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Full Name *'),
                      validator: (v) => (v == null || v.trim().length < 2)
                          ? 'Enter valid name'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: roleCategory,
                      decoration:
                          const InputDecoration(labelText: 'Role Category'),
                      items: const [
                        DropdownMenuItem(
                            value: 'Teacher', child: Text('Teacher')),
                        DropdownMenuItem(
                            value: 'Non-Teaching Staff',
                            child: Text('Non-Teaching Staff')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => roleCategory = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: deptCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Subject / Department *'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: qualCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Qualification'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: phoneCtrl,
                      decoration: const InputDecoration(labelText: 'Phone *'),
                      validator: (v) => (v == null || v.trim().length < 7)
                          ? 'Enter phone'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: emailCtrl,
                      decoration: InputDecoration(
                        labelText:
                            createLogin ? 'Login Email *' : 'Email',
                      ),
                      validator: (v) {
                        final text = (v ?? '').trim();
                        if (createLogin && text.isEmpty) {
                          return 'Email is required for login';
                        }
                        if (text.isNotEmpty && !text.contains('@')) {
                          return 'Enter valid email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: const [
                        DropdownMenuItem(
                            value: 'Active', child: Text('Active')),
                        DropdownMenuItem(
                            value: 'Inactive', child: Text('Inactive')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => status = v);
                      },
                    ),
                    if (existing == null) ...[
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Create Portal Login Account'),
                        subtitle: const Text(
                          'Generate Firebase Auth credentials for Teacher Portal access.',
                          style: TextStyle(fontSize: 12),
                        ),
                        value: createLogin,
                        onChanged: (v) => setState(() => createLogin = v),
                      ),
                      if (createLogin) ...[
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: passwordCtrl,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Temporary Password (min 8 chars) *',
                          ),
                          validator: (v) => (v == null || v.length < 8)
                              ? 'Minimum 8 characters required'
                              : null,
                        ),
                      ],
                    ],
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
                final ok = await controller.saveStaff(
                  StaffMemberModel(
                    id: existing?.id ?? '',
                    employeeId: empCtrl.text.trim(),
                    name: nameCtrl.text.trim(),
                    roleCategory: roleCategory,
                    subjectOrDepartment: deptCtrl.text.trim(),
                    qualification: qualCtrl.text.trim(),
                    phone: phoneCtrl.text.trim(),
                    email: emailCtrl.text.trim(),
                    status: status,
                    hasLogin: existing?.hasLogin ?? false,
                    authUid: existing?.authUid ?? '',
                  ),
                  isEdit: existing != null,
                  createLogin: existing == null && createLogin,
                  password: passwordCtrl.text,
                );
                if (ok && ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(existing == null ? 'Save' : 'Update'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openProvisionLoginDialog(
    BuildContext context,
    TeachersController controller,
    StaffMemberModel member,
  ) async {
    final formKey = GlobalKey<FormState>();
    final emailCtrl = TextEditingController(text: member.email);
    final passwordCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Create Login for ${member.name}'),
        content: SizedBox(
          width: 400,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(labelText: 'Login Email *'),
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Valid email required'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: passwordCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Temporary Password (min 8 chars) *',
                  ),
                  validator: (v) => (v == null || v.length < 8)
                      ? 'Minimum 8 characters required'
                      : null,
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
              final ok = await controller.provisionLogin(
                staffId: member.id,
                email: emailCtrl.text.trim(),
                password: passwordCtrl.text,
              );
              if (ok && ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Create Login'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<TeachersController>()
        ? Get.find<TeachersController>()
        : Get.put(TeachersController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'Teachers & Staff',
            subtitle: 'Manage faculty, departments, and non-teaching staff records.',
            icon: Icons.people_outline,
            onRefresh: controller.fetchStaff,
            actionLabel: 'Add Staff',
            onAction: () => _openFormDialog(context, controller),
          ),
          const SizedBox(height: 20),
          Obx(() {
            if (controller.errorMessage.value.isNotEmpty) {
              return ErpErrorBanner(
                message: controller.errorMessage.value,
                onRetry: controller.fetchStaff,
              );
            }
            return const SizedBox.shrink();
          }),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 280,
                    child: TextField(
                      onChanged: (v) => controller.searchQuery.value = v,
                      decoration: const InputDecoration(
                        hintText: 'Search name, ID, subject, phone...',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                  ),
                  Obx(() => DropdownButton<String>(
                        value: controller.roleFilter.value,
                        items: const [
                          DropdownMenuItem(
                              value: 'All', child: Text('All Roles')),
                          DropdownMenuItem(
                              value: 'Teacher', child: Text('Teachers')),
                          DropdownMenuItem(
                              value: 'Non-Teaching Staff',
                              child: Text('Non-Teaching Staff')),
                        ],
                        onChanged: (v) {
                          if (v != null) controller.roleFilter.value = v;
                        },
                      )),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Obx(() {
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
                icon: Icons.people_outline,
                title: 'No staff records yet',
                subtitle: 'Click Add Staff to create your first teacher or staff record.',
              );
            }

            return Card(
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('EMP ID')),
                    DataColumn(label: Text('NAME')),
                    DataColumn(label: Text('ROLE')),
                    DataColumn(label: Text('SUBJECT / DEPT')),
                    DataColumn(label: Text('PHONE')),
                    DataColumn(label: Text('PORTAL LOGIN')),
                    DataColumn(label: Text('STATUS')),
                    DataColumn(label: Text('ACTIONS')),
                  ],
                  rows: list
                      .map(
                        (m) => DataRow(cells: [
                          DataCell(Text(m.employeeId)),
                          DataCell(Text(m.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600))),
                          DataCell(Text(m.roleCategory)),
                          DataCell(Text(m.subjectOrDepartment)),
                          DataCell(Text(m.phone)),
                          DataCell(
                            m.hasLogin
                                ? const ErpStatusPill(
                                    label: 'Login Active',
                                    color: Colors.teal,
                                  )
                                : TextButton.icon(
                                    onPressed: () => _openProvisionLoginDialog(
                                      context,
                                      controller,
                                      m,
                                    ),
                                    icon: const Icon(
                                      Icons.vpn_key_outlined,
                                      size: 16,
                                    ),
                                    label: const Text('Create Login'),
                                  ),
                          ),
                          DataCell(ErpStatusPill(
                            label: m.status,
                            color: m.status == 'Active'
                                ? Colors.green
                                : Colors.orange,
                          )),
                          DataCell(Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Edit',
                                icon: const Icon(Icons.edit_outlined,
                                    color: Colors.blue),
                                onPressed: () => _openFormDialog(
                                    context, controller,
                                    existing: m),
                              ),
                              IconButton(
                                tooltip: 'Delete',
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.red),
                                onPressed: () async {
                                  if (await showErpDeleteDialog(
                                    context: context,
                                    title: 'Delete Staff Member?',
                                    message: 'Remove ${m.name} from staff?',
                                  )) {
                                    await controller.deleteStaff(m.id);
                                  }
                                },
                              ),
                            ],
                          )),
                        ]),
                      )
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

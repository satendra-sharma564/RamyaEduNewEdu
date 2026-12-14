import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/classes_controller.dart';
import '../models/school_class_model.dart';

class ClassesPage extends StatelessWidget {
  const ClassesPage({super.key});

  Future<void> _openForm(
    BuildContext context,
    ClassesController controller, {
    SchoolClassModel? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final classCtrl = TextEditingController(text: existing?.className ?? '');
    final secCtrl = TextEditingController(text: existing?.section ?? 'A');
    final teacherCtrl =
        TextEditingController(text: existing?.classTeacherName ?? '');
    final subjectsCtrl =
        TextEditingController(text: existing?.subjects.join(', ') ?? '');
    final roomCtrl = TextEditingController(text: existing?.roomNo ?? '');
    final capCtrl =
        TextEditingController(text: (existing?.capacity ?? 40).toString());

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Add Class' : 'Edit Class'),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: classCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Class Name *'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: secCtrl,
                    decoration: const InputDecoration(labelText: 'Section *'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: teacherCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Class Teacher'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: subjectsCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Subjects (comma separated)'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: roomCtrl,
                    decoration: const InputDecoration(labelText: 'Room No'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: capCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Capacity'),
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
              final subjects = subjectsCtrl.text
                  .split(',')
                  .map((s) => s.trim())
                  .where((s) => s.isNotEmpty)
                  .toList();
              final ok = await controller.saveClass(
                SchoolClassModel(
                  id: existing?.id ?? '',
                  className: classCtrl.text.trim(),
                  section: secCtrl.text.trim(),
                  classTeacherName: teacherCtrl.text.trim(),
                  subjects: subjects,
                  roomNo: roomCtrl.text.trim(),
                  capacity: int.tryParse(capCtrl.text.trim()) ?? 40,
                ),
                isEdit: existing != null,
              );
              if (ok && ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(existing == null ? 'Save' : 'Update'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<ClassesController>()
        ? Get.find<ClassesController>()
        : Get.put(ClassesController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'Classes & Subjects',
            subtitle: 'Configure school classes, sections, class teachers, and subjects.',
            icon: Icons.class_outlined,
            onRefresh: controller.fetchClasses,
            actionLabel: 'Add Class',
            onAction: () => _openForm(context, controller),
          ),
          const SizedBox(height: 20),
          Obx(() {
            if (controller.errorMessage.value.isNotEmpty) {
              return ErpErrorBanner(
                message: controller.errorMessage.value,
                onRetry: controller.fetchClasses,
              );
            }
            return const SizedBox.shrink();
          }),
          Obx(() {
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
                icon: Icons.class_outlined,
                title: 'No classes configured yet',
                subtitle: 'Click Add Class to set up academic classes and sections.',
              );
            }

            return Wrap(
              spacing: 16,
              runSpacing: 16,
              children: controller.items
                  .map(
                    (c) => SizedBox(
                      width: 320,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${c.className} - ${c.section}',
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit_outlined,
                                            size: 19, color: Colors.blue),
                                        onPressed: () => _openForm(
                                            context, controller,
                                            existing: c),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline,
                                            size: 19, color: Colors.red),
                                        onPressed: () async {
                                          if (await showErpDeleteDialog(
                                            context: context,
                                            title: 'Delete Class?',
                                            message:
                                                'Delete ${c.className} - ${c.section}?',
                                          )) {
                                            await controller.deleteClass(c.id);
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Teacher: ${c.classTeacherName.isEmpty ? 'Unassigned' : c.classTeacherName}',
                                style: const TextStyle(fontSize: 13),
                              ),
                              Text(
                                'Room: ${c.roomNo.isEmpty ? '-' : c.roomNo} • Capacity: ${c.capacity}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: c.subjects.isEmpty
                                    ? const [
                                        Text('No subjects added',
                                            style: TextStyle(fontSize: 12))
                                      ]
                                    : c.subjects
                                        .map((s) => Chip(
                                              label: Text(s,
                                                  style: const TextStyle(
                                                      fontSize: 11)),
                                              visualDensity:
                                                  VisualDensity.compact,
                                            ))
                                        .toList(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            );
          }),
        ],
      ),
    );
  }
}

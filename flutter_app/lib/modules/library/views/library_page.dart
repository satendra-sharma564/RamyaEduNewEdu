import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/library_controller.dart';
import '../models/library_book_model.dart';

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  Future<void> _openCreateDialog(
    BuildContext context,
    LibraryController controller,
  ) async {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final authorCtrl = TextEditingController();
    final isbnCtrl = TextEditingController();
    final categoryCtrl = TextEditingController(text: 'Textbook');
    final copiesCtrl = TextEditingController(text: '5');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Library Book'),
        content: SizedBox(
          width: 440,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Book Title *'),
                  validator: (v) =>
                      (v == null || v.trim().length < 2) ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: authorCtrl,
                  decoration: const InputDecoration(labelText: 'Author *'),
                  validator: (v) =>
                      (v == null || v.trim().length < 2) ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: isbnCtrl,
                  decoration: const InputDecoration(labelText: 'ISBN'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: categoryCtrl,
                  decoration: const InputDecoration(labelText: 'Category *'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: copiesCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Total Copies *'),
                  validator: (v) {
                    final n = int.tryParse((v ?? '').trim());
                    return (n == null || n < 1) ? 'Enter >= 1' : null;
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
              if (!(formKey.currentState?.validate() ?? false)) return;
              final copies = int.tryParse(copiesCtrl.text.trim()) ?? 1;
              final ok = await controller.createBook({
                'title': titleCtrl.text.trim(),
                'author': authorCtrl.text.trim(),
                'isbn': isbnCtrl.text.trim(),
                'category': categoryCtrl.text.trim(),
                'totalCopies': copies,
                'availableCopies': copies,
              });
              if (ok && ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save Book'),
          ),
        ],
      ),
    );
  }

  Future<void> _openIssueDialog(
    BuildContext context,
    LibraryController controller,
    LibraryBookModel book,
  ) async {
    final formKey = GlobalKey<FormState>();
    final borrowerCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Issue "${book.title}"'),
        content: SizedBox(
          width: 380,
          child: Form(
            key: formKey,
            child: TextFormField(
              controller: borrowerCtrl,
              decoration:
                  const InputDecoration(labelText: 'Student / Staff Name *'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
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
              final ok = await controller.circulateBook(
                id: book.id,
                action: 'issue',
                borrower: borrowerCtrl.text.trim(),
              );
              if (ok && ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Issue Copy'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<LibraryController>()
        ? Get.find<LibraryController>()
        : Get.put(LibraryController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ErpPageHeader(
            title: 'Library',
            subtitle:
                'Manage school book inventory, availability, issue, and return tracking.',
            icon: Icons.local_library_outlined,
            onRefresh: controller.fetchBooks,
            actionLabel: 'Add Book',
            onAction: () => _openCreateDialog(context, controller),
          ),
          const SizedBox(height: 18),
          Obx(() {
            if (controller.errorMessage.value.isNotEmpty) {
              return ErpErrorBanner(
                message: controller.errorMessage.value,
                onRetry: controller.fetchBooks,
              );
            }
            if (controller.isLoading.value && controller.books.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                ),
              );
            }
            if (controller.books.isEmpty) {
              return const ErpEmptyState(
                icon: Icons.local_library_outlined,
                title: 'No library books cataloged yet',
                subtitle:
                    'Click Add Book to build the school library catalog and issue copies.',
              );
            }

            return Card(
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('TITLE')),
                    DataColumn(label: Text('AUTHOR')),
                    DataColumn(label: Text('CATEGORY')),
                    DataColumn(label: Text('ISBN')),
                    DataColumn(label: Text('COPIES')),
                    DataColumn(label: Text('STATUS')),
                    DataColumn(label: Text('LAST BORROWER')),
                    DataColumn(label: Text('ACTION')),
                  ],
                  rows: controller.books.map((book) {
                    final available = book.availableCopies > 0;
                    final canReturn = book.availableCopies < book.totalCopies;
                    return DataRow(
                      cells: [
                        DataCell(Text(
                          book.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        )),
                        DataCell(Text(book.author)),
                        DataCell(Text(book.category)),
                        DataCell(Text(book.isbn.isEmpty ? '-' : book.isbn)),
                        DataCell(
                          Text('${book.availableCopies} / ${book.totalCopies}'),
                        ),
                        DataCell(
                          ErpStatusPill(
                            label: available ? 'Available' : 'All Issued',
                            color: available ? Colors.green : Colors.orange,
                          ),
                        ),
                        DataCell(
                          Text(book.issuedTo.isEmpty ? '-' : book.issuedTo),
                        ),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (available)
                                TextButton(
                                  onPressed: () => _openIssueDialog(
                                    context,
                                    controller,
                                    book,
                                  ),
                                  child: const Text('Issue'),
                                ),
                              if (canReturn)
                                TextButton(
                                  onPressed: () => controller.circulateBook(
                                    id: book.id,
                                    action: 'return',
                                  ),
                                  child: const Text('Return'),
                                ),
                              IconButton(
                                tooltip: 'Delete Book',
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                                onPressed: () async {
                                  final confirm = await showErpDeleteDialog(
                                    context: context,
                                    title: 'Delete Book',
                                    message:
                                        'Remove "${book.title}" from the library catalog?',
                                  );
                                  if (confirm) {
                                    await controller.deleteBook(book.id);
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

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/modules/library/models/library_book_model.dart';
import 'package:ramyaedu_app/shared/widgets/erp_module_widgets.dart';
import '../controllers/staff_portal_controllers.dart';

class StaffLibraryPage extends StatelessWidget {
  const StaffLibraryPage({super.key});

  Future<void> _showAddBookDialog(
    BuildContext context,
    StaffLibraryController controller,
  ) async {
    final titleCtrl = TextEditingController();
    final authorCtrl = TextEditingController();
    final isbnCtrl = TextEditingController();
    final categoryCtrl = TextEditingController(text: 'Academic');
    final copiesCtrl = TextEditingController(text: '5');
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Library Book'),
        content: SizedBox(
          width: 420,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Book Title *'),
                    validator: (v) =>
                        v == null || v.trim().length < 2 ? 'Enter title' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: authorCtrl,
                    decoration: const InputDecoration(labelText: 'Author *'),
                    validator: (v) => v == null || v.trim().length < 2
                        ? 'Enter author'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: categoryCtrl,
                    decoration: const InputDecoration(labelText: 'Category *'),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Enter category' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: isbnCtrl,
                    decoration: const InputDecoration(labelText: 'ISBN'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: copiesCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Total Copies *'),
                    validator: (v) =>
                        (int.tryParse(v ?? '') ?? 0) <= 0 ? 'Enter >= 1' : null,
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
              if (!formKey.currentState!.validate()) return;
              final ok = await controller.addBook({
                'title': titleCtrl.text.trim(),
                'author': authorCtrl.text.trim(),
                'category': categoryCtrl.text.trim(),
                'isbn': isbnCtrl.text.trim(),
                'totalCopies': int.parse(copiesCtrl.text.trim()),
              });
              if (ok && ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save Book'),
          ),
        ],
      ),
    );
  }

  Future<void> _showIssueDialog(
    BuildContext context,
    StaffLibraryController controller,
    LibraryBookModel book,
  ) async {
    final borrowerCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Issue "${book.title}"'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: borrowerCtrl,
            decoration: const InputDecoration(
              labelText: 'Borrower Name / Admission No *',
            ),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Enter borrower name' : null,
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
              final ok = await controller.updateCirculation(
                bookId: book.id,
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
    final controller = Get.isRegistered<StaffLibraryController>()
        ? Get.find<StaffLibraryController>()
        : Get.put(StaffLibraryController());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Obx(() {
        final books = controller.filteredBooks;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ErpPageHeader(
              title: 'Library Desk',
              subtitle:
                  'Catalog school books and manage student/staff circulation.',
              icon: Icons.local_library_outlined,
              onRefresh: controller.fetchBooks,
              actionLabel: 'Add Book',
              onAction: () => _showAddBookDialog(context, controller),
            ),
            const SizedBox(height: 16),
            if (controller.errorMessage.value.isNotEmpty)
              ErpErrorBanner(
                message: controller.errorMessage.value,
                onRetry: controller.fetchBooks,
              ),
            SizedBox(
              width: 360,
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Search by title, author, category, or ISBN...',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (v) => controller.searchQuery.value = v,
              ),
            ),
            const SizedBox(height: 16),
            if (controller.isLoading.value && controller.books.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (books.isEmpty)
              const ErpEmptyState(
                icon: Icons.menu_book_outlined,
                title: 'No library books found',
                subtitle: 'Add books or clear your search filter.',
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: books.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final book = books[index];
                  final canIssue = book.availableCopies > 0;
                  final canReturn = book.availableCopies < book.totalCopies;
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
                                  book.title,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'By ${book.author} • ${book.category}${book.isbn.isNotEmpty ? ' • ISBN: ${book.isbn}' : ''}',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                if (book.issuedTo.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Last issued to: ${book.issuedTo}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.primary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              ErpStatusPill(
                                label:
                                    '${book.availableCopies}/${book.totalCopies} Available',
                                color: canIssue ? Colors.green : Colors.orange,
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                children: [
                                  ElevatedButton(
                                    onPressed: canIssue
                                        ? () => _showIssueDialog(
                                              context,
                                              controller,
                                              book,
                                            )
                                        : null,
                                    child: const Text('Issue'),
                                  ),
                                  OutlinedButton(
                                    onPressed: canReturn
                                        ? () => controller.updateCirculation(
                                              bookId: book.id,
                                              action: 'return',
                                            )
                                        : null,
                                    child: const Text('Return'),
                                  ),
                                ],
                              ),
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

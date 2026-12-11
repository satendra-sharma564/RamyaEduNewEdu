import 'package:flutter/material.dart';

class StudentFilters extends StatelessWidget {
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onStatusChanged;
  final String selectedStatus;

  const StudentFilters({
    super.key,
    required this.onSearch,
    required this.onStatusChanged,
    required this.selectedStatus,
  });

  @override
  Widget build(BuildContext context) {
    const statuses = ['All', 'Active', 'Inactive'];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              onChanged: onSearch,
              decoration: InputDecoration(
                hintText: 'Search name, admission no., phone...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                children: statuses.map((status) {
                  final selected = selectedStatus == status;

                  return ChoiceChip(
                    label: Text(
                        status == 'All' ? 'All Students' : '$status Students'),
                    selected: selected,
                    onSelected: (_) => onStatusChanged(status),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

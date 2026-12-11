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

    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Card(
      elevation: 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: theme.dividerColor.withOpacity(0.4),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Search & Filters',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              onChanged: onSearch,
              decoration: InputDecoration(
                hintText: 'Search name, admission no., phone...',
                hintStyle: TextStyle(
                  color: theme.hintColor,
                  fontSize: 13,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: primaryColor,
                ),
                filled: true,
                fillColor: theme.colorScheme.surface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: theme.dividerColor,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: theme.dividerColor,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: primaryColor,
                    width: 1.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Student Status',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: statuses.map((status) {
                final selected = selectedStatus == status;

                final label =
                    status == 'All' ? 'All Students' : '$status Students';

                return ChoiceChip(
                  label: Text(label),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) => onStatusChanged(status),
                  avatar: Icon(
                    status == 'All'
                        ? Icons.groups_outlined
                        : status == 'Active'
                            ? Icons.check_circle_outline
                            : Icons.person_off_outlined,
                    size: 17,
                    color: selected
                        ? Colors.white
                        : status == 'Active'
                            ? Colors.green
                            : status == 'Inactive'
                                ? Colors.orange
                                : theme.iconTheme.color,
                  ),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? Colors.white
                        : theme.textTheme.bodyMedium?.color,
                  ),
                  selectedColor: primaryColor,
                  backgroundColor: theme.colorScheme.surface,
                  side: BorderSide(
                    color: selected ? primaryColor : theme.dividerColor,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

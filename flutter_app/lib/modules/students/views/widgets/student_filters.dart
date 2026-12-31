import 'package:flutter/material.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';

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

    return Container(
      decoration: AppTheme.elevatedCardDecoration,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.tune_rounded, size: 18, color: AppTheme.indigo),
              SizedBox(width: 8),
              Text(
                'Search & Filters',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            onChanged: onSearch,
            decoration: const InputDecoration(
              hintText: 'Search name, admission no., phone...',
              prefixIcon: Icon(
                Icons.search_rounded,
                color: AppTheme.indigo,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text(
                'Status:',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textSecondary,
                ),
              ),
              ...statuses.map((status) {
                final selected = selectedStatus == status;
                final label =
                    status == 'All' ? 'All Students' : '$status Students';
                final chipColor = status == 'Active'
                    ? AppTheme.success
                    : status == 'Inactive'
                        ? AppTheme.warning
                        : AppTheme.indigo;

                return ChoiceChip(
                  label: Text(label),
                  selected: selected,
                  showCheckmark: false,
                  onSelected: (_) => onStatusChanged(status),
                  avatar: Icon(
                    status == 'All'
                        ? Icons.groups_rounded
                        : status == 'Active'
                            ? Icons.check_circle_rounded
                            : Icons.person_off_rounded,
                    size: 16,
                    color: selected ? Colors.white : chipColor,
                  ),
                  labelStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : AppTheme.textPrimary,
                  ),
                  selectedColor: chipColor,
                  backgroundColor: AppTheme.surfaceMuted,
                  side: BorderSide(
                    color: selected ? chipColor : AppTheme.border,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }
}

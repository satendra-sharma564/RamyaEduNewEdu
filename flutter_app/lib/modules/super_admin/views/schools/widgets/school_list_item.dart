import 'package:flutter/material.dart';

import '../../../models/schools/school_model.dart';
import 'school_details_dialog.dart';

class SchoolListItem extends StatelessWidget {
  final SchoolModel school;

  const SchoolListItem({
    super.key,
    required this.school,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = school.status.toLowerCase() == 'active';

    final statusColor =
        isActive ? const Color(0xFF16A36A) : const Color(0xFFE09A32);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        showDialog<void>(
          context: context,
          builder: (_) => SchoolDetailsDialog(school: school),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFAFBFD),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFE9EDF4),
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF0FF),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.apartment,
                color: Color(0xFF356AE6),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    school.schoolName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Color(0xFF172554),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${school.schoolCode} • ${school.email}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.10),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                school.status.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right_rounded,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}

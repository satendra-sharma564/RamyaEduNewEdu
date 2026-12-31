import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:ramyaedu_app/core/theme/app_theme.dart';
import 'package:ramyaedu_app/shared/widgets/premium_ui_widgets.dart';
import '../../controllers/student_controller.dart';

class StudentSummaryCards extends StatelessWidget {
  const StudentSummaryCards({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<StudentController>();

    return Obx(() {
      final students = controller.students;

      final items = [
        (
          'Total Students',
          students.length,
          'All enrolled records',
          Icons.school_rounded,
          AppTheme.indigo,
        ),
        (
          'Active Students',
          students.where((s) => s.status == 'Active').length,
          'Currently studying',
          Icons.check_circle_rounded,
          AppTheme.success,
        ),
        (
          'Inactive Students',
          students.where((s) => s.status == 'Inactive').length,
          'Archived or on leave',
          Icons.person_off_rounded,
          AppTheme.warning,
        ),
      ];

      return LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 680 ? 3 : 1;

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 16,
              mainAxisSpacing: 14,
              mainAxisExtent: 118,
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              return PremiumStatCard(
                title: item.$1,
                value: item.$2.toString(),
                subtitle: item.$3,
                icon: item.$4,
                color: item.$5,
              );
            },
          );
        },
      );
    });
  }
}

// import 'package:flutter/material.dart';

// import '../../../../core/theme/app_theme.dart';

// class StudentSummaryCards extends StatelessWidget {
//   const StudentSummaryCards({super.key});

//   @override
//   Widget build(BuildContext context) {
//     const items = [
//       ('Total Students', '1,250', Icons.school_outlined),
//       ('Active Students', '1,210', Icons.check_circle_outline),
//       ('Inactive Students', '40', Icons.person_off_outlined),
//     ];

//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final columns = constraints.maxWidth >= 650 ? 3 : 1;

//         return GridView.builder(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: items.length,
//           gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//             crossAxisCount: columns,
//             crossAxisSpacing: 16,
//             mainAxisSpacing: 12,
//             mainAxisExtent: 105,
//           ),
//           itemBuilder: (_, index) {
//             final item = items[index];

//             return Card(
//               child: ListTile(
//                 leading: Icon(item.$3, color: AppTheme.accent, size: 30),
//                 title: Text(item.$1,
//                     style: const TextStyle(
//                         color: AppTheme.textSecondary, fontSize: 12)),
//                 subtitle: Text(item.$2,
//                     style: const TextStyle(
//                         color: AppTheme.textPrimary,
//                         fontSize: 22,
//                         fontWeight: FontWeight.bold)),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';
import '../../controllers/student_controller.dart';

class StudentSummaryCards extends StatelessWidget {
  const StudentSummaryCards({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<StudentController>();

    return Obx(() {
      final students = controller.students;
      final total = students.length;
      final active = students.where((s) => s.status == 'Active').length;
      final inactive = students.where((s) => s.status == 'Inactive').length;

      final items = [
        ('Total Students', total.toString(), Icons.school_outlined),
        ('Active Students', active.toString(), Icons.check_circle_outline),
        ('Inactive Students', inactive.toString(), Icons.person_off_outlined),
      ];

      return LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 650 ? 3 : 1;

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 16,
              mainAxisSpacing: 12,
              mainAxisExtent: 105,
            ),
            itemBuilder: (_, index) {
              final item = items[index];

              return Card(
                child: ListTile(
                  leading: Icon(item.$3, color: AppTheme.accent, size: 30),
                  title: Text(
                    item.$1,
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  subtitle: Text(
                    item.$2,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    });
  }
}

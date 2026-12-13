// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// import '../../core/theme/app_theme.dart';
// import '../controllers/school_admin_layout_controller.dart';
// import '../widgets/school_admin_header.dart';
// import '../widgets/school_admin_sidebar.dart';
// import '../../modules/dashboard/views/dashboard_home.dart';
// import '../../modules/students/views/student_home.dart';

// class SchoolAdminLayout extends StatelessWidget {
//   const SchoolAdminLayout({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final controller = Get.put(SchoolAdminLayoutController());

//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final isDesktop = constraints.maxWidth >= 1100;

//         if (isDesktop) {
//           return Scaffold(
//             body: Row(
//               children: [
//                 SchoolAdminSidebar(
//                   controller: controller,
//                 ),
//                 Expanded(
//                   child: Column(
//                     children: [
//                       const SchoolAdminHeader(
//                         showMenuButton: false,
//                       ),
//                       Expanded(
//                         child: _buildContent(),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           );
//         }

//         return Scaffold(
//           appBar: SchoolAdminHeader(
//             onMenuTap: () {
//               Scaffold.of(context).openDrawer();
//             },
//           ),
//           drawer: Drawer(
//             width: 280,
//             child: SchoolAdminSidebar(
//               controller: controller,
//               onItemSelected: (_) {
//                 Navigator.of(context).pop();
//               },
//             ),
//           ),
//           body: _buildContent(),
//         );
//       },
//     );
//   }

//   Widget _buildContent() {
//     final controller = Get.find<SchoolAdminLayoutController>();

//     return Container(
//       color: AppTheme.background,
//       child: Obx(() {
//         final index = controller.selectedIndex.value;

//         if (index == 0) {
//           return const DashboardHome();
//         }
//         if (index == 1) {
//           return const StudentHome();
//         }
//         return _ModulePlaceholder(
//           title: controller.selectedTitle,
//         );
//       }),
//     );
//   }
// }

// // class _DashboardHome extends StatelessWidget {
// //   const _DashboardHome();

// //   @override
// //   Widget build(BuildContext context) {
// //     return SingleChildScrollView(
// //       padding: const EdgeInsets.all(24),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           const Text(
// //             'Dashboard Overview',
// //             style: TextStyle(
// //               color: AppTheme.textPrimary,
// //               fontSize: 23,
// //               fontWeight: FontWeight.bold,
// //             ),
// //           ),
// //           const SizedBox(height: 6),
// //           const Text(
// //             'Welcome back! Here is your school overview.',
// //             style: TextStyle(
// //               color: AppTheme.textSecondary,
// //               fontSize: 13,
// //             ),
// //           ),
// //           const SizedBox(height: 24),
// //           LayoutBuilder(
// //             builder: (context, constraints) {
// //               final columns = constraints.maxWidth >= 1000
// //                   ? 4
// //                   : constraints.maxWidth >= 600
// //                       ? 2
// //                       : 1;

// //               final cards = [
// //                 const _StatCard(
// //                   title: 'Total Students',
// //                   value: '1,250',
// //                   subtitle: 'Prototype data',
// //                   icon: Icons.school_outlined,
// //                   color: Color(0xFF2563EB),
// //                 ),
// //                 const _StatCard(
// //                   title: 'Teachers & Staff',
// //                   value: '85',
// //                   subtitle: 'Prototype data',
// //                   icon: Icons.people_outline,
// //                   color: Color(0xFF7C3AED),
// //                 ),
// //                 const _StatCard(
// //                   title: "Today's Attendance",
// //                   value: '94.5%',
// //                   subtitle: 'Prototype data',
// //                   icon: Icons.fact_check_outlined,
// //                   color: Color(0xFF16A34A),
// //                 ),
// //                 const _StatCard(
// //                   title: 'Pending Fees',
// //                   value: '₹2.4L',
// //                   subtitle: 'Prototype data',
// //                   icon: Icons.payments_outlined,
// //                   color: Color(0xFFF59E0B),
// //                 ),
// //               ];

// //               return GridView.builder(
// //                 shrinkWrap: true,
// //                 physics: const NeverScrollableScrollPhysics(),
// //                 itemCount: cards.length,
// //                 gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
// //                   crossAxisCount: columns,
// //                   crossAxisSpacing: 16,
// //                   mainAxisSpacing: 16,
// //                   mainAxisExtent: 135,
// //                 ),
// //                 itemBuilder: (context, index) => cards[index],
// //               );
// //             },
// //           ),
// //           const SizedBox(height: 24),
// //           LayoutBuilder(
// //             builder: (context, constraints) {
// //               final isWide = constraints.maxWidth >= 800;

// //               const attendance = _OverviewCard(
// //                 title: 'Attendance Overview',
// //                 icon: Icons.bar_chart,
// //                 child: Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Text(
// //                       'Today’s student attendance',
// //                       style: TextStyle(
// //                         color: AppTheme.textSecondary,
// //                         fontSize: 12,
// //                       ),
// //                     ),
// //                     SizedBox(height: 16),
// //                     LinearProgressIndicator(
// //                       value: 0.945,
// //                       minHeight: 10,
// //                       borderRadius: BorderRadius.all(
// //                         Radius.circular(10),
// //                       ),
// //                       backgroundColor: Color(0xFFE5EAF1),
// //                       color: AppTheme.success,
// //                     ),
// //                     SizedBox(height: 12),
// //                     Text(
// //                       '94.5% Present  •  Prototype data',
// //                       style: TextStyle(
// //                         color: AppTheme.textPrimary,
// //                         fontSize: 12,
// //                         fontWeight: FontWeight.w600,
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               );

// //               const activities = _OverviewCard(
// //                 title: 'Recent Activities',
// //                 icon: Icons.history,
// //                 child: Column(
// //                   children: [
// //                     _ActivityItem(
// //                       title: 'Dashboard created',
// //                       subtitle: 'RamyaEdu UI prototype',
// //                     ),
// //                     Divider(height: 22),
// //                     _ActivityItem(
// //                       title: 'School modules planned',
// //                       subtitle: 'School Admin panel',
// //                     ),
// //                     Divider(height: 22),
// //                     _ActivityItem(
// //                       title: 'Design system configured',
// //                       subtitle: 'Modern Professional ERP',
// //                     ),
// //                   ],
// //                 ),
// //               );

// //               if (isWide) {
// //                 return const Row(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Expanded(child: attendance),
// //                     SizedBox(width: 16),
// //                     Expanded(child: activities),
// //                   ],
// //                 );
// //               }

// //               return const Column(
// //                 children: [
// //                   attendance,
// //                   SizedBox(height: 16),
// //                   activities,
// //                 ],
// //               );
// //             },
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // class _StatCard extends StatelessWidget {
// //   final String title;
// //   final String value;
// //   final String subtitle;
// //   final IconData icon;
// //   final Color color;

// //   const _StatCard({
// //     required this.title,
// //     required this.value,
// //     required this.subtitle,
// //     required this.icon,
// //     required this.color,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Card(
// //       child: Padding(
// //         padding: const EdgeInsets.all(17),
// //         child: Row(
// //           children: [
// //             Container(
// //               width: 46,
// //               height: 46,
// //               decoration: BoxDecoration(
// //                 color: color.withOpacity(0.10),
// //                 borderRadius: BorderRadius.circular(12),
// //               ),
// //               child: Icon(icon, color: color),
// //             ),
// //             const SizedBox(width: 12),
// //             Expanded(
// //               child: Column(
// //                 mainAxisAlignment: MainAxisAlignment.center,
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //                   Text(
// //                     title,
// //                     maxLines: 2,
// //                     overflow: TextOverflow.ellipsis,
// //                     style: const TextStyle(
// //                       color: AppTheme.textSecondary,
// //                       fontSize: 11,
// //                     ),
// //                   ),
// //                   const SizedBox(height: 7),
// //                   Text(
// //                     value,
// //                     style: const TextStyle(
// //                       color: AppTheme.textPrimary,
// //                       fontSize: 21,
// //                       fontWeight: FontWeight.bold,
// //                     ),
// //                   ),
// //                   const SizedBox(height: 3),
// //                   Text(
// //                     subtitle,
// //                     style: const TextStyle(
// //                       color: AppTheme.textSecondary,
// //                       fontSize: 9,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }

// // class _OverviewCard extends StatelessWidget {
// //   final String title;
// //   final IconData icon;
// //   final Widget child;

// //   const _OverviewCard({
// //     required this.title,
// //     required this.icon,
// //     required this.child,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Card(
// //       child: Padding(
// //         padding: const EdgeInsets.all(20),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             Row(
// //               children: [
// //                 Icon(icon, color: AppTheme.accent, size: 20),
// //                 const SizedBox(width: 10),
// //                 Text(
// //                   title,
// //                   style: const TextStyle(
// //                     color: AppTheme.textPrimary,
// //                     fontSize: 15,
// //                     fontWeight: FontWeight.w700,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //             const SizedBox(height: 22),
// //             child,
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }

// // class _ActivityItem extends StatelessWidget {
// //   final String title;
// //   final String subtitle;

// //   const _ActivityItem({
// //     required this.title,
// //     required this.subtitle,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Row(
// //       children: [
// //         const CircleAvatar(
// //           radius: 16,
// //           backgroundColor: Color(0xFFE8EEFA),
// //           child: Icon(
// //             Icons.check,
// //             size: 17,
// //             color: AppTheme.accent,
// //           ),
// //         ),
// //         const SizedBox(width: 12),
// //         Expanded(
// //           child: Column(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               Text(
// //                 title,
// //                 style: const TextStyle(
// //                   color: AppTheme.textPrimary,
// //                   fontSize: 12,
// //                   fontWeight: FontWeight.w600,
// //                 ),
// //               ),
// //               const SizedBox(height: 3),
// //               Text(
// //                 subtitle,
// //                 style: const TextStyle(
// //                   color: AppTheme.textSecondary,
// //                   fontSize: 10,
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// // }

// class _ModulePlaceholder extends StatelessWidget {
//   final String title;

//   const _ModulePlaceholder({
//     required this.title,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Card(
//         child: Padding(
//           padding: const EdgeInsets.all(32),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Icon(
//                 Icons.construction_outlined,
//                 size: 42,
//                 color: AppTheme.accent,
//               ),
//               const SizedBox(height: 16),
//               Text(
//                 title,
//                 style: const TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.bold,
//                   color: AppTheme.textPrimary,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               const Text(
//                 'This module UI will be developed next.',
//                 style: TextStyle(
//                   color: AppTheme.textSecondary,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/theme/app_theme.dart';
import '../controllers/school_admin_layout_controller.dart';
import '../widgets/school_admin_header.dart';
import '../widgets/school_admin_sidebar.dart';
import '../../modules/dashboard/views/dashboard_home.dart';
import '../../modules/students/views/student_home.dart';
import 'school_admin_profile_page.dart';

class SchoolAdminLayout extends StatelessWidget {
  const SchoolAdminLayout({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SchoolAdminLayoutController());

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1100;

        if (isDesktop) {
          return Scaffold(
            body: Row(
              children: [
                SchoolAdminSidebar(
                  controller: controller,
                ),
                Expanded(
                  child: Column(
                    children: [
                      SchoolAdminHeader(
                        showMenuButton: false,
                        onProfilePressed: () {
                          controller.selectMenu(16);
                        },
                      ),
                      Expanded(
                        child: _buildContent(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: SchoolAdminHeader(
            onMenuTap: () {
              Scaffold.of(context).openDrawer();
            },
            onProfilePressed: () {
              controller.selectMenu(16);
            },
          ),
          drawer: Drawer(
            width: 280,
            child: SchoolAdminSidebar(
              controller: controller,
              onItemSelected: (_) {
                Navigator.of(context).pop();
              },
            ),
          ),
          body: _buildContent(),
        );
      },
    );
  }

  Widget _buildContent() {
    final controller = Get.find<SchoolAdminLayoutController>();

    return Container(
      color: AppTheme.background,
      child: Obx(() {
        final index = controller.selectedIndex.value;

        if (index == 0) {
          return const DashboardHome();
        }

        if (index == 1) {
          return const StudentHome();
        }

        if (index == 16) {
          return const SchoolAdminProfilePage();
        }

        return _ModulePlaceholder(
          title: controller.selectedTitle,
        );
      }),
    );
  }
}

class _ModulePlaceholder extends StatelessWidget {
  final String title;

  const _ModulePlaceholder({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.construction_outlined,
                size: 42,
                color: AppTheme.accent,
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'This module UI will be developed next.',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

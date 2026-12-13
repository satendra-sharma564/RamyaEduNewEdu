// import 'package:flutter/material.dart';

// import '../../core/theme/app_theme.dart';

// class SchoolAdminHeader extends StatelessWidget implements PreferredSizeWidget {
//   final VoidCallback? onMenuTap;
//   final bool showMenuButton;

//   const SchoolAdminHeader({
//     super.key,
//     this.onMenuTap,
//     this.showMenuButton = true,
//   });

//   @override
//   Size get preferredSize => const Size.fromHeight(72);

//   @override
//   Widget build(BuildContext context) {
//     return AppBar(
//       toolbarHeight: 72,
//       backgroundColor: AppTheme.surface,
//       elevation: 0,
//       automaticallyImplyLeading: false,
//       leading: showMenuButton
//           ? IconButton(
//               onPressed: onMenuTap,
//               icon: const Icon(Icons.menu),
//             )
//           : null,
//       title: const Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'School Admin Panel',
//             style: TextStyle(
//               color: AppTheme.textPrimary,
//               fontSize: 17,
//               fontWeight: FontWeight.w700,
//             ),
//           ),
//           SizedBox(height: 3),
//           Text(
//             'Manage your school efficiently',
//             style: TextStyle(
//               color: AppTheme.textSecondary,
//               fontSize: 11,
//               fontWeight: FontWeight.normal,
//             ),
//           ),
//         ],
//       ),
//       actions: [
//         IconButton(
//           tooltip: 'Notifications',
//           onPressed: () {},
//           icon: const Icon(
//             Icons.notifications_none_outlined,
//             color: AppTheme.textPrimary,
//           ),
//         ),
//         const SizedBox(width: 8),
//         Container(
//           width: 36,
//           height: 36,
//           decoration: BoxDecoration(
//             color: const Color(0xFFE8EEFA),
//             borderRadius: BorderRadius.circular(50),
//           ),
//           child: const Icon(
//             Icons.person_outline,
//             color: AppTheme.primary,
//           ),
//         ),
//         const SizedBox(width: 10),
//         const Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'School Admin',
//               style: TextStyle(
//                 color: AppTheme.textPrimary,
//                 fontSize: 12,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//             Text(
//               'Administrator',
//               style: TextStyle(
//                 color: AppTheme.textSecondary,
//                 fontSize: 10,
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(width: 20),
//       ],
//     );
//   }
// }

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class SchoolAdminHeader extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onMenuTap;
  final VoidCallback? onProfilePressed;
  final bool showMenuButton;

  const SchoolAdminHeader({
    super.key,
    this.onMenuTap,
    this.onProfilePressed,
    this.showMenuButton = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 72,
      backgroundColor: AppTheme.surface,
      elevation: 0,
      automaticallyImplyLeading: false,
      leading: showMenuButton
          ? IconButton(
              onPressed: onMenuTap,
              icon: const Icon(Icons.menu),
            )
          : null,
      title: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'School Admin Panel',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 3),
          Text(
            'Manage your school efficiently',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.normal,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Notifications',
          onPressed: () {},
          icon: const Icon(
            Icons.notifications_none_outlined,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: onProfilePressed,
          borderRadius: BorderRadius.circular(50),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFE8EEFA),
              borderRadius: BorderRadius.circular(50),
            ),
            child: const Icon(
              Icons.person_outline,
              color: AppTheme.primary,
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'School Admin',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'Administrator',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 10,
              ),
            ),
          ],
        ),
        const SizedBox(width: 20),
      ],
    );
  }
}

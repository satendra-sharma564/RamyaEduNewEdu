import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class AttendanceOverview extends StatelessWidget {
  const AttendanceOverview({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Attendance Overview',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                )),
            SizedBox(height: 20),
            Text("Today's student attendance"),
            SizedBox(height: 12),
            LinearProgressIndicator(
              value: 0.945,
              minHeight: 10,
              borderRadius: BorderRadius.all(Radius.circular(10)),
              backgroundColor: Color(0xFFE5EAF1),
              color: AppTheme.success,
            ),
            SizedBox(height: 12),
            Text('94.5% Present • Prototype data'),
          ],
        ),
      ),
    );
  }
}

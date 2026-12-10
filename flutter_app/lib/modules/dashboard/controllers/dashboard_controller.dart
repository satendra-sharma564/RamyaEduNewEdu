import 'package:flutter/material.dart';
import 'package:ramyaedu_app/modules/dashboard/models/dashboard_stat_model.dart';

class DashboardController {
  final List<DashboardStatModel> stats = const [
    DashboardStatModel(
      title: 'Total Students',
      value: '1,250',
      subtitle: 'Prototype data',
      icon: Icons.school_outlined,
      color: Color(0xFF2563EB),
    ),
    DashboardStatModel(
      title: 'Teachers & Staff',
      value: '85',
      subtitle: 'Prototype data',
      icon: Icons.people_outline,
      color: Color(0xFF7C3AED),
    ),
    DashboardStatModel(
      title: "Today's Attendance",
      value: '94.5%',
      subtitle: 'Prototype data',
      icon: Icons.fact_check_outlined,
      color: Color(0xFF16A34A),
    ),
    DashboardStatModel(
      title: 'Pending Fees',
      value: '₹2.4L',
      subtitle: 'Prototype data',
      icon: Icons.payments_outlined,
      color: Color(0xFFF59E0B),
    ),
  ];
}

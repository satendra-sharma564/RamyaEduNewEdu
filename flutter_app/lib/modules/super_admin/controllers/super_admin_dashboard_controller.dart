import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/super_admin_stat_model.dart';

class SuperAdminDashboardController extends GetxController {
  final RxList<SuperAdminStatModel> stats = <SuperAdminStatModel>[
    const SuperAdminStatModel(
      title: 'Total Schools',
      value: '0',
      subtitle: 'Registered schools',
      icon: Icons.apartment_outlined,
      color: Color(0xFF2563EB),
    ),
    const SuperAdminStatModel(
      title: 'Active Licenses',
      value: '0',
      subtitle: 'Currently active',
      icon: Icons.verified_outlined,
      color: Color(0xFF16A34A),
    ),
    const SuperAdminStatModel(
      title: 'Total Revenue',
      value: '₹0',
      subtitle: 'All-time revenue',
      icon: Icons.currency_rupee,
      color: Color(0xFF7C3AED),
    ),
    const SuperAdminStatModel(
      title: 'Pending Payments',
      value: '0',
      subtitle: 'Awaiting confirmation',
      icon: Icons.pending_actions_outlined,
      color: Color(0xFFF59E0B),
    ),
  ].obs;
}

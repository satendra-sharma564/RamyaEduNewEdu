import 'package:get/get.dart';

import '../controllers/super_admin_dashboard_controller.dart';
import '../controllers/super_admin_layout_controller.dart';

class SuperAdminDashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SuperAdminDashboardController>(
      () => SuperAdminDashboardController(),
    );

    Get.lazyPut<SuperAdminLayoutController>(
      () => SuperAdminLayoutController(),
    );
  }
}

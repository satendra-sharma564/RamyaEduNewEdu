
import 'package:get/get.dart';

import '../../controllers/schools/schools_controller.dart';
import '../../services/schools/schools_repository.dart';

class SchoolsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SchoolsRepository>(
      () => SchoolsRepository(),
    );

    Get.lazyPut<SchoolsController>(
      () => SchoolsController(
        Get.find<SchoolsRepository>(),
      ),
    );
  }
}

import 'package:get/get.dart';
import 'works_home_logic.dart';

class WorksHomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => WorksHomeLogic());
  }
}


import 'package:get/get.dart';
import 'edit_home_logic.dart';

class EditHomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => EditHomeLogic());
  }
}


import 'package:get/get.dart';

import 'edit_long_logic.dart';

class EditLongBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => EditLongLogic());
  }
}
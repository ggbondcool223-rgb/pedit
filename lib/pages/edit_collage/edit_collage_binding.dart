import 'package:get/get.dart';
import 'edit_collage_logic.dart';

class EditCollageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => EditCollageLogic());
  }
}


import 'package:get/get.dart';
import 'edit_free_collage_logic.dart';

class EditFreeCollageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => EditFreeCollageLogic());
  }
}


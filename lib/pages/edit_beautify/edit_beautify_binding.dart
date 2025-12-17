import 'package:get/get.dart';
import 'edit_beautify_logic.dart';

class EditBeautifyBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => EditBeautifyLogic());
  }
}


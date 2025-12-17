import 'package:get/get.dart';
import 'edit_batch_logic.dart';

class EditBatchBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => EditBatchLogic());
  }
}


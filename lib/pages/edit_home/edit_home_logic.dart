import 'package:get/get.dart';

class EditHomeLogic extends GetxController {
  void onCollageTap() {
    Get.toNamed('/edit_collage');
  }

  void onFreeCollageTap() {
    Get.toNamed('/edit_free_collage');
  }

  void onBeautifyTap() {
    Get.toNamed('/edit_beautify');
  }

  void onBatchTap() {
    Get.toNamed('/edit_batch');
  }

  void onLongTap() {
    Get.toNamed('/edit_long');
  }
}


import 'package:get/get.dart';

import 'edit_library_logic.dart';

class EditLibraryBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
      EditLibraryLogic(),
      permanent: true,
    );
  }
}

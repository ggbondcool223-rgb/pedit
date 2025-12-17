import 'package:get/get.dart';
import 'package:photo_edit/pages/edit_home/edit_home_logic.dart';
import 'package:photo_edit/pages/settings/settings_logic.dart';
import 'package:photo_edit/pages/works_home/works_home_logic.dart';
import 'photo_editor_tab_logic.dart';

class PhotoEditorTabBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => PhotoEditorTabLogic());
    Get.lazyPut(() => EditHomeLogic());
    Get.lazyPut(() => WorksHomeLogic());
    Get.lazyPut(() => SettingsLogic());
  }
}


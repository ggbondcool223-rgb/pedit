import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../db_photo_editor/data.dart';

enum StitchType { vertical, horizontal }

class EditLongLogic extends GetxController {

  final db = Get.find<PhotoEditorDB>();

  bool isCapture = false;

  StitchType stitchType = StitchType.vertical;

  List<XFile> selectedImages = [];

  Future<void> pickImages() async {
    try {
      final List<XFile>? images = await ImagePicker()
          .pickMultiImage(imageQuality: 90, maxWidth: 1024, limit: 9);
      if (images != null && images.isNotEmpty) {
        selectedImages = images;
        update();
      }
    } catch (e) {
      Fluttertoast.showToast(
          msg:
          'There is a problem with selecting the picture. Please try again by choosing another one');
    }
  }

  @override
  void onInit() {
    // TODO: implement onInit
    pickImages();
    super.onInit();
  }

}

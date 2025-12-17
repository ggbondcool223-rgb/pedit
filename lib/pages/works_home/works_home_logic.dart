import 'package:get/get.dart';
import '../../db_photo_editor/data.dart';
import '../../db_photo_editor/photo_editor_entity.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'dart:typed_data';
import 'package:photo_manager/photo_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

import 'works_home_view.dart';

class WorksHomeLogic extends GetxController {
  var works = <WorkEntity>[].obs;
  var isEditMode = false.obs;
  var selectedIndices = <int>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadWorks();
  }

  void loadWorks() async {
    try {
      final db = Get.find<PhotoEditorDB>();
      works.value = await db.getWorks();
    } catch (e) {
      Fluttertoast.showToast(msg: 'Load failed');
    }
  }

  void onRefresh() {
    loadWorks();
  }

  void toggleEditMode() {
    isEditMode.value = !isEditMode.value;
    if (!isEditMode.value) {
      selectedIndices.clear();
    }
  }

  void onWorkTap(int index) {
    if (isEditMode.value) {

      if (selectedIndices.contains(index)) {
        selectedIndices.remove(index);
      } else {
        selectedIndices.add(index);
      }
      update();
    } else {
      _showImageViewer(index);
    }
  }

  void _showImageViewer(int initialIndex) {
    Get.to(() => ImageViewerPage(
      images: works.map((w) => w.image).toList(),
      initialIndex: initialIndex,
      onSave: (int index) => saveToGallery(index),
    ));
  }

  Future<void> saveToGallery(int index) async {
    try {
      if (index < 0 || index >= works.length) return;
      
      final imageBytes = works[index].image;

      final PermissionState ps = await PhotoManager.requestPermissionExtend();
      if (!ps.isAuth) {
        Fluttertoast.showToast(msg: 'Permission denied');
        return;
      }


      final timestamp = DateTime.now().millisecondsSinceEpoch;


      final AssetEntity? asset = await PhotoManager.editor.saveImage(imageBytes, filename: 'photo_edit_$timestamp.png',);

      if (asset != null) {
        Fluttertoast.showToast(msg: 'Saved to gallery');
      } else {
        Fluttertoast.showToast(msg: 'Save failed');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Save failed: $e');
    }
  }

  void onDeleteSelected() async {
    if (selectedIndices.isEmpty) {
      Fluttertoast.showToast(msg: 'Please select items to delete');
      return;
    }

    try {
      final db = Get.find<PhotoEditorDB>();
      final indicesToDelete = selectedIndices.toList()..sort((a, b) => b.compareTo(a));
      
      for (var index in indicesToDelete) {
        final work = works[index];
        if (work.id != null) {
          await db.deleteWork(work.id!);
        }
      }

      for (var index in indicesToDelete) {
        works.removeAt(index);
      }

      selectedIndices.clear();
      Fluttertoast.showToast(msg: 'Deleted successfully');
      
      if (works.isEmpty) {
        isEditMode.value = false;
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Delete failed: $e');
    }
  }

  void onSelectAll() {
    if (selectedIndices.length == works.length) {
      selectedIndices.clear();
    } else {
      selectedIndices.clear();
      selectedIndices.addAll(List.generate(works.length, (i) => i));
    }
    update();
  }
}


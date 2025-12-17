import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import '../../db_photo_editor/data.dart';
import '../../db_photo_editor/photo_editor_entity.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:screenshot/screenshot.dart';

class EditBatchLogic extends GetxController {
  final ImagePicker _picker = ImagePicker();
  var images = <File>[].obs;
  var selectedImages = <int>[].obs;
  var activeTool = RxnString(); // 当前激活的工具：filter, blur, background_image, background_color
  var backgroundColor = Colors.transparent.obs;
  var backgroundGradient = Rxn<LinearGradient>();
  var backgroundImage = Rxn<File>();
  var screenshotControllers = <int, ScreenshotController>{}.obs;
  var currentPageIndex = 0.obs;
  var selectedFilter = RxnString();
  var blurValue = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    _loadImages();
  }

  void _loadImages() async {
    final pickedFiles = await _picker.pickMultiImage();
    if (pickedFiles.isNotEmpty) {
      for (var pickedFile in pickedFiles) {
        images.add(File(pickedFile.path));
        screenshotControllers[images.length - 1] = ScreenshotController();
      }
    }
  }

  void onAddImageTap() async {
    final pickedFiles = await _picker.pickMultiImage();
    if (pickedFiles.isNotEmpty) {
      for (var pickedFile in pickedFiles) {
        images.add(File(pickedFile.path));
        screenshotControllers[images.length - 1] = ScreenshotController();
      }
    }
  }


  void onToolTap(String tool) {
    // 每次只能激活一个工具
    if (activeTool.value == tool) {
      activeTool.value = null;
    } else {
      activeTool.value = tool;
    }

    switch (tool) {
      case 'filter':
        _showFilterPicker();
        break;
      case 'blur':
        _showBlurSlider();
        break;
      case 'background_image':
        _showCustomBackground();
        break;
      case 'background_color':
        _showColorPicker();
        break;
    }
  }


  void _showFilterPicker() {
    final filters = [
      {'name': 'None', 'value': 'none'},
      {'name': 'Vintage', 'value': 'vintage'},
      {'name': 'Black & White', 'value': 'bw'},
      {'name': 'Sepia', 'value': 'sepia'},
      {'name': 'Cool', 'value': 'cool'},
      {'name': 'Warm', 'value': 'warm'},
      {'name': 'Bright', 'value': 'bright'},
      {'name': 'Dark', 'value': 'dark'},
    ];
    
    Get.bottomSheet(
      Container(
        height: 300.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.w)),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(16.w),
              child: Text(
                'Select Filter',
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.all(16.w),
                itemCount: filters.length,
                itemBuilder: (context, index) {
                  final filter = filters[index];
                  return Obx(() => ListTile(
                    title: Text(filter['name']!),
                    trailing: selectedFilter.value == filter['value']
                        ? Icon(Icons.check, color: Color(0xFFFF00C7))
                        : null,
                    onTap: () {
                      selectedFilter.value = filter['value'];
                      Get.back();
                      Fluttertoast.showToast(msg: 'Filter applied to all images');
                    },
                  ));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showBlurSlider() {
    Get.bottomSheet(
      Container(
        height: 300.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.w)),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(16.w),
              child: Text(
                'Blur Background',
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Obx(() => Text(
                      'Blur: ${blurValue.value.toStringAsFixed(1)}',
                      style: TextStyle(fontSize: 16.sp),
                    )),
                    SizedBox(height: 20.h),
                    Obx(() => Slider(
                      value: blurValue.value,
                      min: 0.0,
                      max: 20.0,
                      divisions: 40,
                      onChanged: (value) {
                        blurValue.value = value;
                      },
                    )),
                    SizedBox(height: 20.h),
                    ElevatedButton(
                      onPressed: () {
                        Get.back();
                        Fluttertoast.showToast(msg: 'Blur applied to all images');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFFFF00C7),
                        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 12.h),
                      ),
                      child: Text('Apply', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCustomBackground() async {
    final image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      backgroundImage.value = File(image.path);
      Fluttertoast.showToast(msg: 'Background image applied to all images');
    }
  }

  void _showColorPicker() {
    final presetColors = [
      Colors.white,
      Colors.black,
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.yellow,
      Colors.orange,
      Colors.purple,
      Colors.pink,
      Colors.teal,
      Colors.cyan,
      Colors.amber,
      Colors.indigo,
      Colors.brown,
      Colors.grey,
      Color(0xFF0B0B1E),
      Color(0xFF00D4FF),
      Color(0xFFFF00C7),
      Color(0xFF00FFC2),
      Color(0xFFF5F5F5),
      Color(0xFFE0E0E0),
      Color(0xFFBDBDBD),
      Color(0xFF9E9E9E),
      Color(0xFFE8F5E9),
      Color(0xFFE3F2FD),
      Color(0xFFFFF3E0),
      Color(0xFFF3E5F5),
    ];
    Get.bottomSheet(
      Container(
        height: 400.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.w)),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(16.w),
              child: Text(
                'Select Color',
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: EdgeInsets.all(16.w),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                  crossAxisSpacing: 12.w,
                  mainAxisSpacing: 12.h,
                ),
                itemCount: presetColors.length,
                itemBuilder: (context, index) {
                  final color = presetColors[index];
                  return Obx(() => GestureDetector(
                    onTap: () {
                      backgroundColor.value = color;
                      Get.back();
                      Fluttertoast.showToast(msg: 'Color background applied to all images');
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(12.w),
                        border: Border.all(
                          color: backgroundColor.value == color
                              ? Color(0xFFFF00C7)
                              : Colors.grey.withOpacity(0.3),
                          width: backgroundColor.value == color ? 3 : 1,
                        ),
                      ),
                    ),
                  ));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void onSaveTap() async {
    if (images.isEmpty) {
      Fluttertoast.showToast(msg: 'Please select images');
      return;
    }

    try {
      Fluttertoast.showToast(msg: 'Saving...', toastLength: Toast.LENGTH_LONG);
      final db = Get.find<PhotoEditorDB>();
      
      for (var i = 0; i < images.length; i++) {
        final controller = screenshotControllers[i];
        if (controller == null) continue;
        
        final imageBytes = await controller.capture();
        if (imageBytes == null) continue;
        
        final timestamp = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
        final work = WorkEntity(
          image: imageBytes,
          type: 'batch',
          createdAt: timestamp,
        );
        await db.insertWork(work);
      }
      
      Fluttertoast.showToast(msg: 'Saved successfully');
      Get.back();
    } catch (e) {
      Fluttertoast.showToast(msg: 'Save failed: $e');
    }
  }

  void onBackTap() {
    Get.back();
  }
}

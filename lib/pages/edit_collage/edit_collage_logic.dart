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
import '../../common/overlay_item.dart';

class EditCollageLogic extends GetxController {
  final ImagePicker _picker = ImagePicker();
  final ScreenshotController screenshotController = ScreenshotController();
  var selectedImage = Rxn<File>();
  var selectedTool = RxnString();
  var aspectRatio = '1:1'.obs;
  var customRatio = Rxn<Map<String, double>>();
  var marginValue = 10.0.obs;
  var selectedFilter = RxnString();
  var selectedBackground = RxnString();
  var showToolPanel = false.obs;
  var overlayItems = <OverlayItem>[].obs;
  var selectedOverlayId = RxnString();
  var backgroundColor = Colors.transparent.obs;
  var backgroundGradient = Rxn<LinearGradient>();
  var filterMatrix = Rxn<List<double>>();
  var isDoodleMode = false.obs;
  var doodlePaths = <Path>[].obs;
  var currentPath = Rxn<Path>();
  var doodleColor = Color(0xFFFFEBEE).obs;
  var doodleStrokeWidth = 3.0.obs;
  var doodleUpdateCounter = 0.obs;
  var hideOverlayBorders = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadImage();
  }

  void _loadImage() async {
    final image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      selectedImage.value = File(image.path);
    }
  }

  void onToolTap(String tool) {
    if (selectedTool.value == tool && tool != 'doodle') {
      selectedTool.value = null;
      return;
    }

    if (tool != 'doodle') {
      isDoodleMode.value = false;
      selectedTool.value = tool;
    } else {
      selectedTool.value = tool;
    }

    showToolPanel.value = true;

    switch (tool) {
      case 'layout':
        isDoodleMode.value = false;
        _showLayoutSelector();
        break;
      case 'margin':
        isDoodleMode.value = false;
        _showMarginSlider();
        break;
      case 'filter':
        isDoodleMode.value = false;
        _showFilterSelector();
        break;
      case 'sticker':
        isDoodleMode.value = false;
        _showStickerSelector();
        break;
      case 'text':
        isDoodleMode.value = false;
        _showTextEditor();
        break;
      case 'doodle':
        _showDoodleTool();
        break;
      case 'background':
        isDoodleMode.value = false;
        _showBackgroundSelector();
        break;
      case 'add':
        isDoodleMode.value = false;
        _addImage();
        break;
    }
  }

  void _showLayoutSelector() {
    final ratios = [
      '1:1',
      '2:3',
      '3:2',
      '3:4',
      '4:3',
      '16:9',
      '9:16',
      'Custom'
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
                'Select Aspect Ratio',
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.all(16.w),
                itemCount: ratios.length,
                itemBuilder: (context, index) {
                  final ratio = ratios[index];
                  return Obx(() => ListTile(
                        leading: Container(
                          width: 60.w,
                          height: ratio == '1:1'
                              ? 60.w
                              : ratio == '2:3' ||
                                      ratio == '3:4' ||
                                      ratio == '9:16'
                                  ? 90.w
                                  : 40.w,
                          decoration: BoxDecoration(
                            color: Color(0xFFF5F5F5),
                            border: Border.all(
                              color: aspectRatio.value == ratio
                                  ? Color(0xFFFF00C7)
                                  : Colors.transparent,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(8.w),
                          ),
                        ),
                        title: Text(ratio),
                        trailing: aspectRatio.value == ratio
                            ? Icon(Icons.check, color: Color(0xFFFF00C7))
                            : null,
                        onTap: () {
                          if (ratio == 'Custom') {
                            _showCustomRatioDialog();
                          } else {
                            aspectRatio.value = ratio;
                            Get.back();
                          }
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

  void _showCustomRatioDialog() {
    final widthController = TextEditingController();
    final heightController = TextEditingController();
    Get.dialog(
      AlertDialog(
        title: Text('Custom Ratio'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: widthController,
              decoration: InputDecoration(labelText: 'Width'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 16.h),
            TextField(
              controller: heightController,
              decoration: InputDecoration(labelText: 'Height'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final width = double.tryParse(widthController.text);
              final height = double.tryParse(heightController.text);
              if (width != null && height != null && width > 0 && height > 0) {
                customRatio.value = {'width': width, 'height': height};
                aspectRatio.value = 'Custom';
                Get.back();
                Get.back();
              }
            },
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showMarginSlider() {
    Get.bottomSheet(
      Container(
        height: 200.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.w)),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(16.w),
              child: Text(
                'Margin: ${marginValue.value.toInt()}',
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: Obx(() => Slider(
                    value: marginValue.value,
                    min: 0,
                    max: 100,
                    divisions: 100,
                    onChanged: (value) {
                      marginValue.value = value;
                      update();
                    },
                  )),
            ),
            Padding(
              padding: EdgeInsets.all(16.w),
              child: ElevatedButton(
                onPressed: () {
                  showToolPanel.value = false;
                  Get.back();
                },
                child: Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterSelector() {
    final filters = {
      'None': null,
      'Vintage': [
        0.9,
        0.5,
        0.1,
        0.0,
        0.0,
        0.0,
        0.9,
        0.5,
        0.1,
        0.0,
        0.0,
        0.0,
        0.9,
        0.5,
        0.1,
        0.0,
        0.0,
        0.0,
        0.0,
        0.0
      ],
      'Black & White': [
        0.2126,
        0.7152,
        0.0722,
        0.0,
        0.0,
        0.2126,
        0.7152,
        0.0722,
        0.0,
        0.0,
        0.2126,
        0.7152,
        0.0722,
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        1.0,
        0.0
      ],
      'Warm': [
        1.2,
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        1.1,
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        0.9,
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        1.0,
        0.0
      ],
      'Cool': [
        0.9,
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        1.0,
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        1.2,
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        1.0,
        0.0
      ],
      'Bright': [
        1.3,
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        1.3,
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        1.3,
        0.0,
        0.0,
        0.0,
        0.0,
        0.0,
        1.0,
        0.0
      ],
    };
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
                  final filterName = filters.keys.elementAt(index);
                  final matrix = filters[filterName];
                  return Obx(() => ListTile(
                        title: Text(filterName),
                        trailing: selectedFilter.value == filterName
                            ? Icon(Icons.check, color: Color(0xFFFF00C7))
                            : null,
                        onTap: () {
                          selectedFilter.value = filterName;
                          filterMatrix.value = matrix;
                          Get.back();
                          Fluttertoast.showToast(
                              msg: 'Filter applied: $filterName');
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

  void _showStickerSelector() {
    final emojis = [
      '😀',
      '😃',
      '😄',
      '😁',
      '😆',
      '😅',
      '😂',
      '🤣',
      '😊',
      '😇',
      '🙂',
      '🙃',
      '😉',
      '😌',
      '😍',
      '🥰',
      '😘',
      '😗',
      '😙',
      '😚',
      '😋',
      '😛',
      '😝',
      '😜',
      '🤪',
      '🤨',
      '🧐',
      '🤓',
      '😎',
      '🤩',
      '🥳',
      '😏',
      '😒',
      '😞',
      '😔',
      '😟',
      '😕',
      '🙁',
      '☹️',
      '😣',
      '😖',
      '😫',
      '😩',
      '🥺',
      '😢',
      '😭',
      '😤',
      '😠',
      '😡',
      '🤬',
      '🤯',
      '😳',
      '🥵',
      '🥶',
      '😱',
      '😨',
      '😰',
      '😥',
      '😓',
      '🤗',
      '🤔',
      '🤭',
      '🤫',
      '🤥',
      '😶',
      '😐',
      '😑',
      '😬',
      '🙄',
      '😯',
      '😦',
      '😧',
      '😮',
      '😲',
      '🥱',
      '😴',
      '🤤',
      '😪',
      '😵',
      '🤐',
      '🥴',
      '🤢',
      '🤮',
      '🤧',
      '😷',
      '🤒',
      '🤕',
      '🤑',
      '🤠',
      '😈',
      '👿',
      '👹',
      '👺',
      '🤡',
      '💩',
      '👻',
      '💀',
      '☠️',
      '👽',
      '👾',
      '🤖',
      '🎃',
      '😺',
      '😸',
      '😹',
      '😻',
      '😼',
      '😽',
      '🙀',
      '😿',
      '😾'
    ];
    Get.bottomSheet(
      Container(
        height: 500.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.w)),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(16.w),
              child: Text(
                'Select Emoji',
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: EdgeInsets.all(16.w),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 8,
                  crossAxisSpacing: 8.w,
                  mainAxisSpacing: 8.h,
                ),
                itemCount: emojis.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () {
                      final item = OverlayItem(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        type: 'emoji',
                        position: Offset(160.w, 160.h),
                        emoji: emojis[index],
                      );
                      overlayItems.add(item);
                      Get.back();
                      Fluttertoast.showToast(msg: 'Emoji added');
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(8.w),
                      ),
                      child: Center(
                        child: Text(
                          emojis[index],
                          style: TextStyle(fontSize: 24.sp),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTextEditor() {
    final textController = TextEditingController();
    var textColor = Colors.white.obs;
    var textSize = 20.0.obs;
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
    ];
    Get.bottomSheet(
      Container(
        height: 500.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.w)),
        ),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(16.w),
                child: Text(
                  'Add Text',
                  style:
                      TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(16.w),
                child: TextField(
                  controller: textController,
                  decoration: InputDecoration(
                    hintText: 'Enter text',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              Obx(() => Column(
                    children: [
                      Text('Size: ${textSize.value.toInt()}'),
                      Slider(
                        value: textSize.value,
                        min: 12,
                        max: 48,
                        onChanged: (value) => textSize.value = value,
                      ),
                      SizedBox(height: 16.h),
                      Text('Color'),
                      SizedBox(height: 8.h),
                      Wrap(
                        spacing: 12.w,
                        runSpacing: 12.h,
                        children: presetColors.map((color) {
                          return GestureDetector(
                            onTap: () => textColor.value = color,
                            child: Container(
                              width: 40.w,
                              height: 40.w,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: textColor.value == color
                                      ? Color(0xFFFF00C7)
                                      : Colors.grey,
                                  width: textColor.value == color ? 3 : 1,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  )),
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ElevatedButton(
                      onPressed: () => Get.back(),
                      child: Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        if (textController.text.isNotEmpty) {
                          final item = OverlayItem(
                            id: DateTime.now()
                                .millisecondsSinceEpoch
                                .toString(),
                            type: 'text',
                            position: Offset(160.w, 160.h),
                            text: textController.text,
                            textColor: textColor.value,
                            textSize: textSize.value,
                          );
                          overlayItems.add(item);
                          Get.back();
                          Fluttertoast.showToast(msg: 'Text added');
                        }
                      },
                      child: Text('Add'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDoodleTool() {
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
                'Doodle Tool',
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
              ),
            ),
            Obx(() => Column(
                  children: [
                    Text('Color'),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Colors.red,
                        Colors.blue,
                        Colors.green,
                        Colors.yellow,
                        Colors.orange,
                        Colors.purple,
                        Colors.black,
                        Colors.white,
                      ].map((color) {
                        return GestureDetector(
                          onTap: () => doodleColor.value = color,
                          child: Container(
                            width: 40.w,
                            height: 40.w,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: doodleColor.value == color
                                    ? Color(0xFFFF00C7)
                                    : Colors.grey,
                                width: doodleColor.value == color ? 3 : 1,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    SizedBox(height: 16.h),
                    Text('Width: ${doodleStrokeWidth.value.toInt()}'),
                    Slider(
                      value: doodleStrokeWidth.value,
                      min: 1,
                      max: 10,
                      onChanged: (value) => doodleStrokeWidth.value = value,
                    ),
                  ],
                )),
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      isDoodleMode.value = true;
                      selectedTool.value = 'doodle';
                      Get.back();
                      Fluttertoast.showToast(msg: 'Doodle mode activated');
                    },
                    child: Text('Start Drawing'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      doodlePaths.clear();
                      currentPath.value = null;
                      Fluttertoast.showToast(msg: 'Cleared');
                    },
                    child: Text('Clear'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      isDoodleMode.value = false;
                      selectedTool.value = null;
                      Get.back();
                    },
                    child: Text('Done'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void onDoodlePanStart(Offset position) {
    if (!isDoodleMode.value) return;
    final path = Path();
    path.moveTo(position.dx, position.dy);
    currentPath.value = path;
    doodleUpdateCounter.value++;
  }

  void onDoodlePanUpdate(Offset position) {
    if (!isDoodleMode.value || currentPath.value == null) return;
    currentPath.value!.lineTo(position.dx, position.dy);
    doodleUpdateCounter.value++;
  }

  void onDoodlePanEnd() {
    if (!isDoodleMode.value || currentPath.value == null) return;
    doodlePaths.add(Path.from(currentPath.value!));
    currentPath.value = null;
    doodleUpdateCounter.value++;
  }

  void _showBackgroundSelector() {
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
      Color(0xFFF5F5F5),
      Color(0xFFE0E0E0),
      Color(0xFFBDBDBD),
      Color(0xFF9E9E9E),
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
                'Select Background',
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: EdgeInsets.all(16.w),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  crossAxisSpacing: 12.w,
                  mainAxisSpacing: 12.h,
                ),
                itemCount: presetColors.length + 3,
                itemBuilder: (context, index) {
                  if (index < presetColors.length) {
                    final color = presetColors[index];
                    return Obx(() => GestureDetector(
                          onTap: () {
                            backgroundColor.value = color;
                            selectedBackground.value = 'Color';
                            Get.back();
                            Fluttertoast.showToast(
                                msg: 'Background color applied');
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
                  } else if (index == presetColors.length) {
                    return GestureDetector(
                      onTap: () {
                        backgroundColor.value = Colors.transparent;
                        selectedBackground.value = 'PNG';
                        Get.back();
                        Fluttertoast.showToast(msg: 'Transparent background');
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(12.w),
                          border: Border.all(color: Colors.grey, width: 1),
                        ),
                        child: Icon(Icons.grid_on, size: 30.w),
                      ),
                    );
                  } else if (index == presetColors.length + 1) {
                    return GestureDetector(
                      onTap: () => _showGradientPicker(),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFFFF00C7), Color(0xFF00FFC2)],
                          ),
                          borderRadius: BorderRadius.circular(12.w),
                        ),
                        child: Icon(Icons.gradient,
                            size: 30.w, color: Colors.white),
                      ),
                    );
                  } else {
                    return GestureDetector(
                      onTap: () => _showColorPicker(),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(12.w),
                          border: Border.all(color: Colors.grey, width: 1),
                        ),
                        child: Icon(Icons.palette, size: 30.w),
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showColorPicker() {
    final colors = [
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
    ];
    Get.bottomSheet(
      Container(
        height: 200.h,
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: colors.map((color) {
                  return GestureDetector(
                    onTap: () {
                      backgroundColor.value = color;
                      selectedBackground.value = 'Color';
                      Get.back();
                    },
                    child: Container(
                      width: 40.w,
                      height: 40.w,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.grey, width: 1),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showGradientPicker() {
    final gradients = [
      [Color(0xFFFF00C7), Color(0xFF00FFC2)],
      [Color(0xFF4ECDC4), Color(0xFFFFE66D)],
      [Color(0xFFFF6B6B), Color(0xFF95E1D3)],
    ];
    Get.bottomSheet(
      Container(
        height: 200.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.w)),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(16.w),
              child: Text(
                'Select Gradient',
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: gradients.asMap().entries.map((entry) {
                  return GestureDetector(
                    onTap: () {
                      selectedBackground.value = 'Gradient';
                      backgroundGradient.value = LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: entry.value,
                      );
                      backgroundColor.value = Colors.transparent;
                      Get.back();
                      Fluttertoast.showToast(
                          msg: 'Gradient background applied');
                    },
                    child: Container(
                      width: 80.w,
                      height: 80.w,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: entry.value),
                        borderRadius: BorderRadius.circular(12.w),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addImage() async {
    final image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final item = OverlayItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: 'image',
        position: Offset(160.w, 160.h),
        imageFile: File(image.path),
      );
      overlayItems.add(item);
      Fluttertoast.showToast(msg: 'Image added');
    }
  }

  void onOverlayDragStart(String id) {
    selectedOverlayId.value = id;
  }

  void onOverlayDragUpdate(String id, Offset newPosition) {
    final index = overlayItems.indexWhere((item) => item.id == id);
    if (index != -1) {
      final item = overlayItems[index];
      overlayItems[index] = item.copyWith(position: newPosition);
    }
  }

  void onOverlayDelete(String id) {
    overlayItems.removeWhere((item) => item.id == id);
    if (selectedOverlayId.value == id) {
      selectedOverlayId.value = null;
    }
  }

  void onOverlayScale(String id, double scale) {
    final index = overlayItems.indexWhere((item) => item.id == id);
    if (index != -1) {
      final item = overlayItems[index];
      overlayItems[index] = item.copyWith(scale: scale);
    }
  }

  void onSaveTap() async {
    if (selectedImage.value == null) {
      Fluttertoast.showToast(msg: 'Please select an image');
      return;
    }

    try {
      hideOverlayBorders.value = true;
      selectedOverlayId.value = null;
      await Future.delayed(Duration(milliseconds: 100));
      
      final imageBytes = await screenshotController.capture();
      
      hideOverlayBorders.value = false;
      
      if (imageBytes == null) {
        Fluttertoast.showToast(msg: 'Capture failed');
        return;
      }

      final db = Get.find<PhotoEditorDB>();
      final timestamp =
          DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());

      final work = WorkEntity(
        image: imageBytes,
        type: 'collage',
        createdAt: timestamp,
      );
      await db.insertWork(work);
      Fluttertoast.showToast(msg: 'Saved successfully');
      Get.back();
    } catch (e) {
      hideOverlayBorders.value = false;
      Fluttertoast.showToast(msg: 'Save failed: $e');
    }
  }

  Future<Uint8List?> captureImage() async {
    return await screenshotController.capture();
  }

  void onBackTap() {
    Get.back();
  }
}

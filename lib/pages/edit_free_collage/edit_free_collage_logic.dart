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

class EditFreeCollageLogic extends GetxController {
  final ImagePicker _picker = ImagePicker();
  final ScreenshotController screenshotController = ScreenshotController();
  var images = <File>[].obs;
  var selectedTool = RxnString();
  var marginValue = 5.0.obs;
  var selectedBackground = RxnString();
  var selectedFilter = RxnString();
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
  var imagePositions = <int, Offset>{}.obs;
  var imageMargins = <int, double>{}.obs;
  var imageMarginColors = <int, Color>{}.obs;
  var imageSize = 120.0.obs;

  @override
  void onInit() {
    super.onInit();
    _loadImages();
  }

  void _loadImages() async {

    try {
      final images = await _picker.pickMultiImage();
      if (images.isNotEmpty) {
        for (var image in images) {
          final index = this.images.length;
          this.images.add(File(image.path));
          imageMargins[index] = marginValue.value;
          imageMarginColors[index] = Colors.white;
          _calculateImagePosition(index);
        }
        Fluttertoast.showToast(msg: '${images.length} images added');
      } else {
        final image = await _picker.pickImage(source: ImageSource.gallery);
        if (image != null) {
          final index = this.images.length;
          this.images.add(File(image.path));
          imageMargins[index] = marginValue.value;
          imageMarginColors[index] = Colors.white;
          _calculateImagePosition(index);
          Fluttertoast.showToast(msg: 'Image added');
        }
      }
    } catch (e) {
      
    }
  }

  void _calculateImagePosition(int index) {
    final screenWidth = Get.width;
    final cols = 3;
    final margin = imageMargins[index] ?? marginValue.value;
    final itemWidth = imageSize.value + margin * 2;
    final col = index % cols;
    final row = index ~/ cols;
    final spacing = 16.w;
    final totalWidth = cols * itemWidth + (cols - 1) * spacing;
    final x = (screenWidth - totalWidth) / 2 + col * (itemWidth + spacing);
    final y = row * (itemWidth + spacing) + margin;
    imagePositions[index] = Offset(x, y);
  }

  void onAddImageTap() async {
    try {
      final images = await _picker.pickMultiImage();
      if (images.isNotEmpty) {
        for (var image in images) {
          final index = this.images.length;
          this.images.add(File(image.path));
          imageMargins[index] = marginValue.value;
          imageMarginColors[index] = Colors.white;
          _calculateImagePosition(index);
        }
        Fluttertoast.showToast(msg: '${images.length} images added');
      } else {
        final image = await _picker.pickImage(source: ImageSource.gallery);
        if (image != null) {
          final index = this.images.length;
          this.images.add(File(image.path));
          imageMargins[index] = marginValue.value;
          imageMarginColors[index] = Colors.white;
          _calculateImagePosition(index);
          Fluttertoast.showToast(msg: 'Image added');
        }
      }
    } catch (e) {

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

    switch (tool) {
      case 'background':
        isDoodleMode.value = false;
        _showBackgroundSelector();
        break;
      case 'margin':
        isDoodleMode.value = false;
        _showMarginSlider();
        break;
      case 'text':
        isDoodleMode.value = false;
        _showTextEditor();
        break;
      case 'sticker':
        isDoodleMode.value = false;
        _showStickerSelector();
        break;
      case 'filter':
        isDoodleMode.value = false;
        _showFilterSelector();
        break;
      case 'doodle':
        _showDoodleTool();
        break;
    }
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

  void _showMarginSlider() {
    final selectedIndex = selectedOverlayId.value?.replaceAll('image_', '');
    final index = selectedIndex != null ? int.tryParse(selectedIndex) : null;

    Get.bottomSheet(
      Container(
        width: double.infinity,
        height: 350.h,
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
                  index != null
                      ? 'Image Margin & Color'
                      : 'Default Margin: ${marginValue.value.toInt()}',
                  style:
                      TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                ),
              ),
              Obx(() {
                final currentMargin =
                    index != null && imageMargins.containsKey(index)
                        ? imageMargins[index]!
                        : marginValue.value;
                return Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16.w),
                      child: Text('Margin: ${currentMargin.toInt()}'),
                    ),
                    Slider(
                      value: currentMargin,
                      min: 0,
                      max: 50,
                      divisions: 50,
                      onChanged: (value) {
                        if (index != null) {
                          imageMargins[index] = value;
                          _calculateImagePosition(index);
                        } else {
                          marginValue.value = value;
                          for (var i = 0; i < images.length; i++) {
                            imageMargins[i] = value;
                            _calculateImagePosition(i);
                          }
                        }
                        update();
                      },
                    ),
                    SizedBox(height: 16.h),
                    Padding(
                      padding: EdgeInsets.all(16.w),
                      child: Text('Margin Color'),
                    ),
                    Container(
                      height: 60.h,
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Wrap(
                        spacing: 8.w,
                        runSpacing: 8.w,
                        children: [
                          Colors.white,
                          Colors.black,
                          Colors.red,
                          Colors.blue,
                          Colors.green,
                          Colors.yellow,
                          Colors.orange,
                          Colors.purple,
                        ].map((color) {
                          final currentColor = index != null &&
                                  imageMarginColors.containsKey(index)
                              ? imageMarginColors[index]!
                              : Colors.white;
                          return GestureDetector(
                            onTap: () {
                              if (index != null) {
                                imageMarginColors[index] = color;
                              } else {
                                for (var i = 0; i < images.length; i++) {
                                  imageMarginColors[i] = color;
                                }
                              }
                              update();
                            },
                            child: Container(
                              width: 40.w,
                              height: 40.w,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: currentColor == color
                                      ? Color(0xFFFF00C7)
                                      : Colors.grey,
                                  width: currentColor == color ? 3 : 1,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                );
              }),
              Padding(
                padding: EdgeInsets.all(16.w),
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  child: Text('Done'),
                ),
              ),
            ],
          ),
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

  void onImageDragStart(int index) {
    selectedOverlayId.value = 'image_$index';
    if (!imagePositions.containsKey(index)) {
      _calculateImagePosition(index);
    }
  }

  void onImageDragUpdate(int index, Offset delta) {
    if (imagePositions.containsKey(index)) {
      final currentPos = imagePositions[index]!;
      imagePositions[index] = Offset(
        currentPos.dx + delta.dx,
        currentPos.dy + delta.dy,
      );
    }
  }

  void onImageDelete(int index) {
    if (index >= images.length) return;

    images.removeAt(index);
    imagePositions.remove(index);
    imageMargins.remove(index);
    imageMarginColors.remove(index);

    final tempPositions = Map<int, Offset>.from(imagePositions);
    final tempMargins = Map<int, double>.from(imageMargins);
    final tempMarginColors = Map<int, Color>.from(imageMarginColors);

    imagePositions.clear();
    imageMargins.clear();
    imageMarginColors.clear();

    for (var i = 0; i < images.length; i++) {
      if (i < index) {
        imagePositions[i] = tempPositions[i] ?? Offset(0, 0);
        imageMargins[i] = tempMargins[i] ?? marginValue.value;
        imageMarginColors[i] = tempMarginColors[i] ?? Colors.white;
      } else {
        imageMargins[i] = tempMargins[i + 1] ?? marginValue.value;
        imageMarginColors[i] = tempMarginColors[i + 1] ?? Colors.white;
      }
      _calculateImagePosition(i);
    }

    if (selectedOverlayId.value == 'image_$index') {
      selectedOverlayId.value = null;
    }
  }

  void onSaveTap() async {
    if (images.isEmpty && overlayItems.isEmpty) {
      Fluttertoast.showToast(msg: 'Please add images');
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
        type: 'free_collage',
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

  void onBackTap() {
    Get.back();
  }
}

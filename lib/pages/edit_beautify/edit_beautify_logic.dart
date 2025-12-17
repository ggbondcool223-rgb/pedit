import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart' as image_picker;
import 'dart:io';
import 'dart:typed_data';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../../db_photo_editor/data.dart';
import '../../db_photo_editor/photo_editor_entity.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:screenshot/screenshot.dart';
import 'package:image/image.dart' as img;
import 'package:image_cropper/image_cropper.dart';
import '../../common/overlay_item.dart';

class EditBeautifyLogic extends GetxController {
  final image_picker.ImagePicker _picker = image_picker.ImagePicker();
  final ScreenshotController screenshotController = ScreenshotController();
  var selectedImage = Rxn<File>();
  var selectedTool = RxnString();
  var selectedFilter = RxnString();
  var brightness = 0.0.obs;
  var contrast = 1.0.obs;
  var saturation = 1.0.obs;
  var colorAdjustMatrix = Rxn<List<double>>();
  var overlayItems = <OverlayItem>[].obs;
  var selectedOverlayId = RxnString();
  var filterMatrix = Rxn<List<double>>();
  var isDoodleMode = false.obs;
  var doodlePaths = <Path>[].obs;
  var currentPath = Rxn<Path>();
  var doodleColor = Color(0xFFFFEBEE).obs;
  var doodleStrokeWidth = 3.0.obs;
  var doodleUpdateCounter = 0.obs;
  var hideOverlayBorders = false.obs;
  var borderWidth = 0.0.obs;
  var borderColor = Colors.white.obs;

  @override
  void onInit() {
    super.onInit();
    _loadImage();
  }

  void _loadImage() async {
    final image = await _picker.pickImage(source: image_picker.ImageSource.gallery);
    if (image != null) {
      selectedImage.value = File(image.path);
      _updateColorMatrix();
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
      case 'crop':
        _showCropTool();
        break;
      case 'filter':
        _showFilterSelector();
        break;
      case 'color':
        _showColorAdjuster();
        break;
      case 'sticker':
        _showStickerSelector();
        break;
      case 'add':
        _addImage();
        break;
      case 'text':
        _showTextEditor();
        break;
      case 'cutout':
        _showCutoutTool();
        break;
      case 'doodle':
        _showDoodleTool();
        break;
    }
  }

  void _showCropTool() async {
    if (selectedImage.value == null) {
      Fluttertoast.showToast(msg: 'No image selected');
      return;
    }
    
    await _applyCrop();
  }

  Future<void> _applyCrop() async {
    try {
      if (selectedImage.value == null) return;
      
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: selectedImage.value!.path,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Image',
            toolbarColor: Color(0xFF0B0B1E),
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false,
          ),
          IOSUiSettings(
            title: 'Crop Image',
            aspectRatioLockEnabled: false,
            resetAspectRatioEnabled: true,
          ),
        ],
      );
      
      if (croppedFile != null) {
        selectedImage.value = File(croppedFile.path);
        Fluttertoast.showToast(msg: 'Crop applied');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Crop failed: $e');
    }
  }

  void _showFilterSelector() {
    final filters = {
      'None': null,
      'Vintage': [0.9, 0.5, 0.1, 0.0, 0.0, 0.0, 0.9, 0.5, 0.1, 0.0, 0.0, 0.0, 0.9, 0.5, 0.1, 0.0, 0.0, 0.0, 0.0, 0.0],
      'Black & White': [0.2126, 0.7152, 0.0722, 0.0, 0.0, 0.2126, 0.7152, 0.0722, 0.0, 0.0, 0.2126, 0.7152, 0.0722, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0],
      'Warm': [1.2, 0.0, 0.0, 0.0, 0.0, 0.0, 1.1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.9, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0],
      'Cool': [0.9, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.2, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0],
      'Bright': [1.3, 0.0, 0.0, 0.0, 0.0, 0.0, 1.3, 0.0, 0.0, 0.0, 0.0, 0.0, 1.3, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0],
      'Sepia': [0.393, 0.769, 0.189, 0.0, 0.0, 0.349, 0.686, 0.168, 0.0, 0.0, 0.272, 0.534, 0.131, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0],
    };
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
                      Fluttertoast.showToast(msg: 'Filter applied: $filterName');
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

  void _showColorAdjuster() {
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
                'Color Adjustment',
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  children: [
                    Obx(() => Column(
                      children: [
                        Text('Brightness: ${brightness.value.toStringAsFixed(1)}'),
                        Slider(
                          value: brightness.value,
                          min: -1.0,
                          max: 1.0,
                          divisions: 200,
                          onChanged: (value) {
                            brightness.value = value;
                            _updateColorMatrix();
                          },
                        ),
                      ],
                    )),
                    Obx(() => Column(
                      children: [
                        Text('Contrast: ${contrast.value.toStringAsFixed(1)}'),
                        Slider(
                          value: contrast.value,
                          min: 0.0,
                          max: 2.0,
                          divisions: 200,
                          onChanged: (value) {
                            contrast.value = value;
                            _updateColorMatrix();
                          },
                        ),
                      ],
                    )),
                    Obx(() => Column(
                      children: [
                        Text('Saturation: ${saturation.value.toStringAsFixed(1)}'),
                        Slider(
                          value: saturation.value,
                          min: 0.0,
                          max: 2.0,
                          divisions: 200,
                          onChanged: (value) {
                            saturation.value = value;
                            _updateColorMatrix();
                          },
                        ),
                      ],
                    )),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(16.w),
              child: ElevatedButton(
                onPressed: () {
                  Get.back();
                  Fluttertoast.showToast(msg: 'Color adjusted');
                },
                child: Text('Apply'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showStickerSelector() {
    final emojis = ['😀', '😃', '😄', '😁', '😆', '😅', '😂', '🤣', '😊', '😇', '🙂', '🙃', '😉', '😌', '😍', '🥰', '😘', '😗', '😙', '😚', '😋', '😛', '😝', '😜', '🤪', '🤨', '🧐', '🤓', '😎', '🤩', '🥳', '😏', '😒', '😞', '😔', '😟', '😕', '🙁', '☹️', '😣', '😖', '😫', '😩', '🥺', '😢', '😭', '😤', '😠', '😡', '🤬', '🤯', '😳', '🥵', '🥶', '😱', '😨', '😰', '😥', '😓', '🤗', '🤔', '🤭', '🤫', '🤥', '😶', '😐', '😑', '😬', '🙄', '😯', '😦', '😧', '😮', '😲', '🥱', '😴', '🤤', '😪', '😵', '🤐', '🥴', '🤢', '🤮', '🤧', '😷', '🤒', '🤕', '🤑', '🤠', '😈', '👿', '👹', '👺', '🤡', '💩', '👻', '💀', '☠️', '👽', '👾', '🤖', '🎃', '😺', '😸', '😹', '😻', '😼', '😽', '🙀', '😿', '😾'];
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

  void _addImage() async {
    final image = await _picker.pickImage(source: image_picker.ImageSource.gallery);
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
                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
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
                            id: DateTime.now().millisecondsSinceEpoch.toString(),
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

  void _updateColorMatrix() {
    final b = brightness.value;
    final c = contrast.value;
    final s = saturation.value;
    
    final lumR = 0.2126;
    final lumG = 0.7152;
    final lumB = 0.0722;
    
    final sr = (1 - s) * lumR;
    final sg = (1 - s) * lumG;
    final sb = (1 - s) * lumB;
    
    final t = (1.0 - c) / 2.0;
    
    final matrix = [
      (sr + s) * c, sg * c, sb * c, 0.0, b * 255 + t * 255,
      sr * c, (sg + s) * c, sb * c, 0.0, b * 255 + t * 255,
      sr * c, sg * c, (sb + s) * c, 0.0, b * 255 + t * 255,
      0.0, 0.0, 0.0, 1.0, 0.0,
    ];
    
    colorAdjustMatrix.value = matrix.map((e) => e.toDouble()).toList();
  }

  void _showCutoutTool() {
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
                'Cutout Tool',
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: Center(
                child: Text('Remove background from image'),
              ),
            ),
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
                    onPressed: () async {
                      await _applyCutout();
                      Get.back();
                    },
                    child: Text('Remove Background'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _applyCutout() async {
    try {
      if (selectedImage.value == null) {
        Fluttertoast.showToast(msg: 'No image selected');
        return;
      }
      
      Fluttertoast.showToast(msg: 'Processing cutout...', toastLength: Toast.LENGTH_LONG);

      final originalImageBytes = await selectedImage.value!.readAsBytes();
      
      final output = await compute(_processCutout, originalImageBytes);
      
      if (output == null) {
        Fluttertoast.showToast(msg: 'Cutout failed');
        return;
      }

      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateFormat('yyyyMMddHHmmss').format(DateTime.now());
      final file = File('${directory.path}/cutout_$timestamp.png');
      await file.writeAsBytes(output);

      selectedImage.value = file;
      selectedImage.refresh();
      Fluttertoast.showToast(msg: 'Cutout completed');
    } catch (e) {
      Fluttertoast.showToast(msg: 'Cutout failed: $e');
    }
  }

  static Future<Uint8List?> _processCutout(Uint8List imageBytes) async {
    try {
      final image = img.decodeImage(imageBytes);
      if (image == null) return null;

      final width = image.width;
      final height = image.height;
      
      final output = _removeBackgroundStatic(image, width, height);
      final pngBytes = img.encodePng(output);
      return Uint8List.fromList(pngBytes);
    } catch (e) {
      print('Cutout error: $e');
      return null;
    }
  }

  static img.Image _removeBackgroundStatic(img.Image image, int width, int height) {
    final cornerSamples = <List<int>>[];
    final sampleSize = math.min(10, width ~/ 4);
    
    for (var i = 0; i < sampleSize; i++) {
      for (var j = 0; j < sampleSize; j++) {
        final p1 = image.getPixel(i, j);
        cornerSamples.add([p1.r.toInt(), p1.g.toInt(), p1.b.toInt()]);
        
        final p2 = image.getPixel(width - 1 - i, j);
        cornerSamples.add([p2.r.toInt(), p2.g.toInt(), p2.b.toInt()]);
        
        final p3 = image.getPixel(i, height - 1 - j);
        cornerSamples.add([p3.r.toInt(), p3.g.toInt(), p3.b.toInt()]);
        
        final p4 = image.getPixel(width - 1 - i, height - 1 - j);
        cornerSamples.add([p4.r.toInt(), p4.g.toInt(), p4.b.toInt()]);
      }
    }
    
    if (cornerSamples.isEmpty) return image;
    
    final avgR = cornerSamples.map((c) => c[0]).reduce((a, b) => a + b) ~/ cornerSamples.length;
    final avgG = cornerSamples.map((c) => c[1]).reduce((a, b) => a + b) ~/ cornerSamples.length;
    final avgB = cornerSamples.map((c) => c[2]).reduce((a, b) => a + b) ~/ cornerSamples.length;
    
    final threshold = 40.0;
    final output = img.Image(width: width, height: height);
    
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final pixel = image.getPixel(x, y);
        final r = pixel.r.toInt();
        final g = pixel.g.toInt();
        final b = pixel.b.toInt();
        final a = pixel.a.toInt();
        
        final colorDiff = math.sqrt(
          math.pow(r - avgR, 2) +
          math.pow(g - avgG, 2) +
          math.pow(b - avgB, 2)
        );
        
        if (colorDiff < threshold) {
          output.setPixel(x, y, img.ColorRgba8(0, 0, 0, 0));
        } else {
          output.setPixel(x, y, img.ColorRgba8(r, g, b, a));
        }
      }
    }
    
    return _refineCutoutStatic(output, width, height);
  }

  static img.Image _refineCutoutStatic(img.Image image, int width, int height) {
    final output = img.Image(width: width, height: height);
    
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final pixel = image.getPixel(x, y);
        final a = pixel.a.toInt();
        
        if (a == 0) {
          int transparentNeighbors = 0;
          int totalNeighbors = 0;
          
          for (var dy = -1; dy <= 1; dy++) {
            for (var dx = -1; dx <= 1; dx++) {
              if (dx == 0 && dy == 0) continue;
              final nx = x + dx;
              final ny = y + dy;
              if (nx >= 0 && nx < width && ny >= 0 && ny < height) {
                totalNeighbors++;
                if (image.getPixel(nx, ny).a.toInt() == 0) {
                  transparentNeighbors++;
                }
              }
            }
          }
          
          if (totalNeighbors > 0 && transparentNeighbors / totalNeighbors > 0.7) {
            output.setPixel(x, y, img.ColorRgba8(0, 0, 0, 0));
          } else {
            output.setPixel(x, y, pixel);
          }
        } else {
          output.setPixel(x, y, pixel);
        }
      }
    }
    
    return output;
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
      final timestamp = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());

      final work = WorkEntity(
        image: imageBytes,
        type: 'beautify',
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

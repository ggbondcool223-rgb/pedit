import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:styled_widget/styled_widget.dart';
import 'dart:io';
import 'package:screenshot/screenshot.dart';
import '../../common/overlay_item.dart';
import 'edit_free_collage_logic.dart';

class EditFreeCollageView extends GetView<EditFreeCollageLogic> {
  const EditFreeCollageView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Free Collage'),
        actions: [
          TextButton(
            onPressed: () => controller.onSaveTap(),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF00C7), Color(0xFFFF6BC7)],
                ),
                borderRadius: BorderRadius.circular(20.w),
              ),
              child: Text(
                'Save',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: Screenshot(
                controller: controller.screenshotController,
                child: Obx(() {
                  return Container(
                    width: double.infinity,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: controller.selectedBackground.value == 'Gradient' ||
                              controller.backgroundColor.value == Colors.transparent
                          ? null
                          : controller.backgroundColor.value,
                      gradient: controller.selectedBackground.value == 'Gradient'
                          ? controller.backgroundGradient.value
                          : null,
                    ),
                    child: Stack(
                      children: [
                        _buildPreview(),
                        Positioned.fill(
                          child: _buildDoodleCanvas(),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
            _buildToolbar(),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview() {
    return Obx(() {
      double maxHeight = 0;
      double maxWidth = Get.width;
      
      if (controller.images.isEmpty && controller.overlayItems.isEmpty) {
        return Container(
          width: double.infinity,
          height: Get.height * 0.6,
          child: Center(child: Text('No images selected')),
        );
      }
      
      for (var entry in controller.images.asMap().entries) {
        final index = entry.key;
        final position = controller.imagePositions[index];
        if (position != null) {
          final margin = controller.imageMargins[index] ?? controller.marginValue.value;
          final itemHeight = controller.imageSize.value + margin * 2;
          final itemWidth = controller.imageSize.value + margin * 2;
          final bottom = position.dy + itemHeight;
          final right = position.dx + itemWidth;
          if (bottom > maxHeight) maxHeight = bottom;
          if (right > maxWidth) maxWidth = right;
        }
      }
      
      for (var item in controller.overlayItems) {
        final bottom = item.position.dy + 100.h;
        final right = item.position.dx + 100.w;
        if (bottom > maxHeight) maxHeight = bottom;
        if (right > maxWidth) maxWidth = right;
      }
      
      maxHeight = maxHeight > 0 ? maxHeight + 100.h : Get.height * 0.6;
      maxWidth = maxWidth > 0 ? maxWidth + 100.w : Get.width;
      
      return SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: maxWidth,
            minHeight: maxHeight,
          ),
          child: Container(
            width: maxWidth,
            height: maxHeight,
            child: Stack(
              children: [
                ...controller.images.asMap().entries.map((entry) {
                  final index = entry.key;
                  final image = entry.value;
                  return _buildImageItem(image, index);
                }),
                ...controller.overlayItems.map((item) => _buildOverlayItem(item)),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildImageItem(File image, int index) {
    return Obx(() {
      final isSelected = controller.selectedOverlayId.value == 'image_$index';
      final position = controller.imagePositions[index];
      if (position == null) return SizedBox.shrink();
      
      final margin = controller.imageMargins[index] ?? controller.marginValue.value;
      final marginColor = controller.imageMarginColors[index] ?? Colors.white;
      
      return Positioned(
        left: position.dx,
        top: position.dy,
        child: GestureDetector(
          onTap: () => controller.selectedOverlayId.value = 'image_$index',
          onLongPress: () {
            Get.dialog(
              AlertDialog(
                title: Text('Delete'),
                content: Text('Delete this image?'),
                actions: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () {
                      controller.onImageDelete(index);
                      Get.back();
                    },
                    child: Text('Delete'),
                  ),
                ],
              ),
            );
          },
          onPanStart: (details) {
            controller.onImageDragStart(index);
          },
          onPanUpdate: (details) {
            controller.onImageDragUpdate(index, details.delta);
          },
          onPanEnd: (_) {
          },
          child: Container(
            width: controller.imageSize.value + margin * 2,
            height: controller.imageSize.value + margin * 2,
            decoration: BoxDecoration(
              color: marginColor,
              borderRadius: BorderRadius.circular(12.w),
              border: Border.all(
                color: isSelected && !controller.hideOverlayBorders.value
                    ? Color(0xFFFF00C7)
                    : Colors.transparent,
                width: isSelected && !controller.hideOverlayBorders.value ? 3 : 0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            padding: EdgeInsets.all(margin),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8.w),
              child: ColorFiltered(
                colorFilter: controller.filterMatrix.value != null
                    ? ColorFilter.matrix(controller.filterMatrix.value!)
                    : ColorFilter.mode(Colors.transparent, BlendMode.dst),
                child: Image.file(
                  image,
                  width: controller.imageSize.value,
                  height: controller.imageSize.value,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildOverlayItem(OverlayItem item) {
    return Obx(() {
      final isSelected = controller.selectedOverlayId.value == item.id;
      return Positioned(
        left: item.position.dx,
        top: item.position.dy,
        child: GestureDetector(
          onTap: () => controller.selectedOverlayId.value = item.id,
          onLongPress: () {
            Get.dialog(
              AlertDialog(
                title: Text('Delete'),
                content: Text('Delete this item?'),
                actions: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () {
                      controller.onOverlayDelete(item.id);
                      Get.back();
                    },
                    child: Text('Delete'),
                  ),
                ],
              ),
            );
          },
          onPanStart: (details) {
            controller.onOverlayDragStart(item.id);
          },
          onPanUpdate: (details) {
            controller.onOverlayDragUpdate(
              item.id,
              Offset(
                item.position.dx + details.delta.dx,
                item.position.dy + details.delta.dy,
              ),
            );
          },
          child: Transform.scale(
            scale: item.scale,
            child: _buildOverlayContent(item,
                isSelected: isSelected,
                hideBorder: controller.hideOverlayBorders.value),
          ),
        ),
      );
    });
  }

  Widget _buildOverlayContent(OverlayItem item,
      {bool isSelected = false, bool hideBorder = false}) {
    Widget content;
    if (item.type == 'emoji') {
      content = Text(
        item.emoji ?? '',
        style: TextStyle(fontSize: 40.sp),
      );
    } else if (item.type == 'text') {
      content = Text(
        item.text ?? '',
        style: TextStyle(
          fontSize: item.textSize ?? 20.sp,
          color: item.textColor ?? Colors.white,
          fontWeight: FontWeight.bold,
        ),
      );
    } else if (item.type == 'image' && item.imageFile != null) {
      content = Image.file(
        item.imageFile!,
        width: 100.w,
        height: 100.w,
        fit: BoxFit.cover,
      );
    } else {
      content = Container();
    }

    return Container(
      decoration: isSelected && !hideBorder
          ? BoxDecoration(
              border: Border.all(color: Color(0xFFFF00C7), width: 2),
              borderRadius: BorderRadius.circular(4.w),
            )
          : null,
      child: content,
    );
  }

  Widget _buildToolbar() {
    return Container(
      width: double.infinity,
      height: 80.h,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Color(0xFF0B0B1E),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const AlwaysScrollableScrollPhysics(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildToolItem(Icons.image, 'Background', 'background'),
            _buildToolItem(Icons.square, 'Margin', 'margin'),
            _buildToolItem(Icons.text_fields, 'Text', 'text'),
            _buildToolItem(Icons.sentiment_satisfied, 'Sticker', 'sticker'),
            _buildToolItem(Icons.add_circle, 'Add', 'add'),
            _buildToolItem(Icons.filter, 'Filter', 'filter'),
            _buildToolItem(Icons.edit, 'Doodle', 'doodle'),
          ],
        ),
      ),
    );
  }

  Widget _buildDoodleCanvas() {
    return Obx(() => IgnorePointer(
          ignoring: !controller.isDoodleMode.value,
          child: GestureDetector(
            onPanStart: controller.isDoodleMode.value
                ? (details) =>
                    controller.onDoodlePanStart(details.localPosition)
                : null,
            onPanUpdate: controller.isDoodleMode.value
                ? (details) =>
                    controller.onDoodlePanUpdate(details.localPosition)
                : null,
            onPanEnd: controller.isDoodleMode.value
                ? (_) => controller.onDoodlePanEnd()
                : null,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              child: Obx(() => CustomPaint(
                    key: ValueKey(controller.doodleUpdateCounter.value),
                    painter: DoodlePainter(
                      paths: controller.doodlePaths,
                      currentPath: controller.currentPath.value,
                      color: controller.doodleColor.value,
                      strokeWidth: controller.doodleStrokeWidth.value,
                    ),
                  )),
            ),
          ),
        ));
  }

  Widget _buildToolItem(IconData icon, String label, String tool) {
    return Obx(() {
      final isSelected = controller.selectedTool.value == tool ||
          (tool == 'doodle' && controller.isDoodleMode.value);
      return GestureDetector(
        onTap: () {
          if (tool == 'add') {
            controller.onAddImageTap();
          } else {
            controller.onToolTap(tool);
          }
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Color(0xFF00FFC2) : Colors.white,
              size: 24.w,
            ),
            SizedBox(height: 8.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                color: isSelected ? Color(0xFF00FFC2) : Colors.white,
              ),
            ),
          ],
        ).marginOnly(right: 15.w),
      );
    });
  }
}

class DoodlePainter extends CustomPainter {
  final List<Path> paths;
  final Path? currentPath;
  final Color color;
  final double strokeWidth;

  DoodlePainter({
    required this.paths,
    this.currentPath,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final path in paths) {
      canvas.drawPath(path, paint);
    }

    if (currentPath != null) {
      canvas.drawPath(currentPath!, paint);
    }
  }

  @override
  bool shouldRepaint(DoodlePainter oldDelegate) {
    return oldDelegate.paths != paths ||
        oldDelegate.currentPath != currentPath ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

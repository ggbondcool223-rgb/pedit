import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:styled_widget/styled_widget.dart';
import 'dart:io';
import 'package:screenshot/screenshot.dart';
import 'edit_beautify_logic.dart';
import '../../common/overlay_item.dart';

class EditBeautifyView extends GetView<EditBeautifyLogic> {
  const EditBeautifyView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Beautify'),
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
              child: Container(
                width: double.infinity,
                height: double.infinity,
                color: Colors.transparent,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Screenshot(
                      controller: controller.screenshotController,
                      child: Container(
                        width: 320.w,height: 320.w,
                        child: Stack(
                          children: [
                            _buildPreview(),
                            _buildDoodleCanvas(),
                          ],
                        ),
                      ),
                    )
                  ],
                ),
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
      if (controller.selectedImage.value == null) {
        return Center(child: Text('No image selected'));
      }
      return Container(
        width: 320.w,
        height: 320.w,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.w),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 24,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20.w),
          child: Stack(
            children: [
              ColorFiltered(
                colorFilter: _getCombinedColorFilter(),
                child: Image.file(
                  controller.selectedImage.value!,
                  width: 320.w,
                  height: 320.w,
                  fit: BoxFit.cover,
                ),
              ),
              ...controller.overlayItems
                  .map((item) => _buildOverlayItem(item)),
            ],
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

  ColorFilter _getCombinedColorFilter() {
    final filterMatrix = controller.filterMatrix.value;
    final colorMatrix = controller.colorAdjustMatrix.value;

    if (filterMatrix != null && colorMatrix != null) {
      final combined = List<double>.generate(20, (i) {
        if (i < 4) {
          return filterMatrix[i] * colorMatrix[i];
        } else if (i < 19) {
          return filterMatrix[i] + colorMatrix[i];
        } else {
          return filterMatrix[i] * colorMatrix[i];
        }
      });
      return ColorFilter.matrix(combined);
    } else if (filterMatrix != null) {
      return ColorFilter.matrix(filterMatrix);
    } else if (colorMatrix != null) {
      return ColorFilter.matrix(colorMatrix);
    }
    return ColorFilter.mode(Colors.transparent, BlendMode.dst);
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
            _buildToolItem(Icons.crop, 'Crop', 'crop'),
            _buildToolItem(Icons.filter, 'Filter', 'filter'),
            _buildToolItem(Icons.tune, 'Color', 'color'),
            _buildToolItem(Icons.sentiment_satisfied, 'Sticker', 'sticker'),
            _buildToolItem(Icons.add_circle, 'Add', 'add'),
            _buildToolItem(Icons.text_fields, 'Text', 'text'),
            _buildToolItem(Icons.content_cut, 'Cutout', 'cutout'),
            _buildToolItem(Icons.edit, 'Doodle', 'doodle'),
          ],
        ),
      ),
    );
  }

  Widget _buildDoodleCanvas() {
    return Obx(() => IgnorePointer(
          ignoring: !controller.isDoodleMode.value,
          child: ClipRect(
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
                width: 320.w,
                height: 320.w,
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
          ),
        ));
  }

  Widget _buildToolItem(IconData icon, String label, String tool) {
    return Obx(() {
      final isSelected = controller.selectedTool.value == tool ||
          (tool == 'doodle' && controller.isDoodleMode.value);
      return GestureDetector(
        onTap: () => controller.onToolTap(tool),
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

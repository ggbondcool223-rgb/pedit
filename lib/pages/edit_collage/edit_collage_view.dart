import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:styled_widget/styled_widget.dart';
import 'dart:io';
import 'package:screenshot/screenshot.dart';
import 'edit_collage_logic.dart';
import '../../common/overlay_item.dart';

class EditCollageView extends GetView<EditCollageLogic> {
  const EditCollageView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Collage'),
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
                      color: controller.selectedBackground.value ==
                                  'Gradient' ||
                              controller.backgroundColor.value ==
                                  Colors.transparent
                          ? null
                          : controller.backgroundColor.value,
                      gradient: controller.selectedBackground.value ==
                              'Gradient'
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
      if (controller.selectedImage.value == null) {
        return Center(child: Text('No image selected'));
      }

      final ratio = controller.aspectRatio.value;
      final margin = controller.marginValue.value;
      double containerWidth = MediaQuery.of(Get.context!).size.width;
      double containerHeight = MediaQuery.of(Get.context!).size.height -
          AppBar().preferredSize.height -
          MediaQuery.of(Get.context!).padding.top -
          100.h;

      double previewWidth = containerWidth - margin * 2;
      double previewHeight = previewWidth;

      if (ratio == '1:1') {
        previewHeight = previewWidth;
      } else if (ratio == '2:3') {
        previewHeight = previewWidth * 1.5;
      } else if (ratio == '3:2') {
        previewHeight = previewWidth * 2 / 3;
      } else if (ratio == '3:4') {
        previewHeight = previewWidth * 4 / 3;
      } else if (ratio == '4:3') {
        previewHeight = previewWidth * 3 / 4;
      } else if (ratio == '16:9') {
        previewHeight = previewWidth * 9 / 16;
      } else if (ratio == '9:16') {
        previewHeight = previewWidth * 16 / 9;
      } else if (ratio == 'Custom' && controller.customRatio.value != null) {
        final custom = controller.customRatio.value!;
        previewHeight = previewWidth * (custom['height']! / custom['width']!);
      }

      if (previewHeight > containerHeight - margin * 2) {
        previewHeight = containerHeight - margin * 2;
        previewWidth = previewHeight;
        if (ratio != '1:1') {
          if (ratio == '2:3' || ratio == '3:4' || ratio == '9:16') {
            previewWidth = previewHeight * 2 / 3;
          } else if (ratio == '3:2' || ratio == '4:3' || ratio == '16:9') {
            previewWidth = previewHeight * 3 / 2;
          } else if (ratio == 'Custom' &&
              controller.customRatio.value != null) {
            final custom = controller.customRatio.value!;
            previewWidth =
                previewHeight * (custom['width']! / custom['height']!);
          }
        }
      }

      return Center(
        child: Container(
          width: previewWidth,
          height: previewHeight,
          margin: EdgeInsets.all(margin),
          decoration: BoxDecoration(
            color: Colors.transparent,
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
                  colorFilter: controller.filterMatrix.value != null
                      ? ColorFilter.matrix(controller.filterMatrix.value!)
                      : ColorFilter.mode(Colors.transparent, BlendMode.dst),
                  child: Image.file(
                    controller.selectedImage.value!,
                    width: previewWidth,
                    height: previewHeight,
                    fit: BoxFit.cover,
                  ),
                ),
                ...controller.overlayItems
                    .map((item) => _buildOverlayItem(item)),
              ],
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
            _buildToolItem(Icons.grid_on, 'Layout', 'layout'),
            _buildToolItem(Icons.square, 'Margin', 'margin'),
            _buildToolItem(Icons.filter, 'Filter', 'filter'),
            _buildToolItem(Icons.sentiment_satisfied, 'Sticker', 'sticker'),
            _buildToolItem(Icons.text_fields, 'Text', 'text'),
            _buildToolItem(Icons.edit, 'Doodle', 'doodle'),
            _buildToolItem(Icons.image, 'Background', 'background'),
            _buildToolItem(Icons.add_circle, 'Add', 'add'),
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

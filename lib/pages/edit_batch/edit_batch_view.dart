import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:styled_widget/styled_widget.dart';
import 'dart:io';
import 'dart:ui';
import 'package:screenshot/screenshot.dart';
import 'edit_batch_logic.dart';

class EditBatchView extends GetView<EditBatchLogic> {
  const EditBatchView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Batch Edit'),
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
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(child: _buildImageSlider()),
            _buildToolbar(),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSlider() {
    return Obx(() {
      if (controller.images.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.image, size: 64.w, color: Colors.grey),
              SizedBox(height: 16.h),
              Text(
                'No images selected',
                style: TextStyle(fontSize: 16.sp, color: Colors.grey),
              ),
              SizedBox(height: 24.h),
              ElevatedButton.icon(
                onPressed: () => controller.onAddImageTap(),
                icon: Icon(Icons.add_photo_alternate),
                label: Text('Add Images'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFFF00C7),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                ),
              ),
            ],
          ),
        );
      }

      return Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: PageController(viewportFraction: 0.8),
              onPageChanged: (index) {
                controller.currentPageIndex.value = index;
              },
              itemCount: controller.images.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: EdgeInsets.only(left: 16.w, right: 16.w,top: 50.h),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16.w),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: AspectRatio(
                      aspectRatio: 1.0,
                      child: Screenshot(
                        controller: controller.screenshotControllers[index]!,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16.w),
                          child: _buildImageWithBackground(index),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: 16.h),
          Obx(() => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              controller.images.length,
              (index) => Container(
                width: 8.w,
                height: 8.w,
                margin: EdgeInsets.symmetric(horizontal: 4.w),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: controller.currentPageIndex.value == index
                      ? Color(0xFFFF00C7)
                      : Colors.grey.withOpacity(0.3),
                ),
              ),
            ),
          )),
          SizedBox(height: 16.h),
        ],
      );
    });
  }

  Widget _buildImageWithBackground(int index) {
    return Obx(() {
      Widget imageWidget = Image.file(
        controller.images[index],
        fit: BoxFit.cover,
      );

      // 先应用滤镜（如果设置了）
      imageWidget = _applyFilter(imageWidget);

      // 再应用模糊（如果设置了）
      if (controller.blurValue.value > 0) {
        imageWidget = ImageFiltered(
          imageFilter: ImageFilter.blur(
            sigmaX: controller.blurValue.value,
            sigmaY: controller.blurValue.value,
          ),
          child: imageWidget,
        );
      }

      // 最后应用背景（背景图片或背景颜色）
      if (controller.backgroundImage.value != null) {
        return Stack(
          fit: StackFit.expand,
          children: [
            Image.file(
              controller.backgroundImage.value!,
              fit: BoxFit.cover,
            ),
            Container(
              color: Colors.white.withOpacity(0.3),
              child: imageWidget,
            ),
          ],
        );
      }

      if (controller.backgroundColor.value != Colors.transparent) {
        return Container(
          color: controller.backgroundColor.value,
          child: imageWidget,
        );
      }

      return imageWidget;
    });
  }

  Widget _applyFilter(Widget imageWidget) {
    return Obx(() {
      final filter = controller.selectedFilter.value;
      if (filter == null || filter == 'none') {
        return imageWidget;
      }

      ColorFilter? colorFilter;
      switch (filter) {
        case 'vintage':
          colorFilter = ColorFilter.matrix([
            0.9, 0.5, 0.1, 0, 0,
            0.3, 0.8, 0.1, 0, 0,
            0.2, 0.3, 0.5, 0, 0,
            0, 0, 0, 1, 0,
          ]);
          break;
        case 'bw':
          colorFilter = ColorFilter.matrix([
            0.2126, 0.7152, 0.0722, 0, 0,
            0.2126, 0.7152, 0.0722, 0, 0,
            0.2126, 0.7152, 0.0722, 0, 0,
            0, 0, 0, 1, 0,
          ]);
          break;
        case 'sepia':
          colorFilter = ColorFilter.matrix([
            0.393, 0.769, 0.189, 0, 0,
            0.349, 0.686, 0.168, 0, 0,
            0.272, 0.534, 0.131, 0, 0,
            0, 0, 0, 1, 0,
          ]);
          break;
        case 'cool':
          colorFilter = ColorFilter.matrix([
            1, 0, 0, 0, 0,
            0, 1, 0.2, 0, 0,
            0, 0, 1, 0, 0,
            0, 0, 0, 1, 0,
          ]);
          break;
        case 'warm':
          colorFilter = ColorFilter.matrix([
            1, 0.2, 0, 0, 0,
            0, 1, 0, 0, 0,
            0, 0, 1, 0, 0,
            0, 0, 0, 1, 0,
          ]);
          break;
        case 'bright':
          colorFilter = ColorFilter.matrix([
            1.2, 0, 0, 0, 0,
            0, 1.2, 0, 0, 0,
            0, 0, 1.2, 0, 0,
            0, 0, 0, 1, 0,
          ]);
          break;
        case 'dark':
          colorFilter = ColorFilter.matrix([
            0.8, 0, 0, 0, 0,
            0, 0.8, 0, 0, 0,
            0, 0, 0.8, 0, 0,
            0, 0, 0, 1, 0,
          ]);
          break;
      }

      if (colorFilter != null) {
        return ColorFiltered(
          colorFilter: colorFilter,
          child: imageWidget,
        );
      }

      return imageWidget;
    });
  }

  Widget _buildToolbar() {
    return Container(
      height: 80.h,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Color(0xFF0B0B1E),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildToolItem(Icons.filter, 'Filter', 'filter'),
          _buildToolItem(Icons.blur_on, 'Blur', 'blur'),
          _buildToolItem(Icons.image, 'Background', 'background_image'),
          _buildToolItem(Icons.palette, 'Color', 'background_color'),
        ],
      ),
    );
  }

  Widget _buildToolItem(IconData icon, String label, String tool) {
    return GestureDetector(
      onTap: () => controller.onToolTap(tool),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 24.w,
            height: 24.w,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12.w),
            ),
            child: Icon(icon, color: Colors.white, size: 24.w),
          ),
          SizedBox(height: 8.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

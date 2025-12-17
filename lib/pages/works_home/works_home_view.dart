import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:photo_edit/main.dart';
import 'package:styled_widget/styled_widget.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'works_home_logic.dart';

class WorksHomeView extends GetView<WorksHomeLogic> {
  const WorksHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Works',style: TextStyle(color: Colors.black),),
        actions: [
          Obx(() => Row(
                children: [
                  if (controller.isEditMode.value) ...[
                    TextButton(
                      onPressed: controller.onSelectAll,
                      child: Text(
                        controller.selectedIndices.length ==
                                controller.works.length
                            ? 'Deselect All'
                            : 'Select All',
                        style: TextStyle(color: Color(0xFFFF00C7)),
                      ),
                    ),
                    if (controller.selectedIndices.isNotEmpty)
                      TextButton(
                        onPressed: controller.onDeleteSelected,
                        child: Text(
                          'Delete (${controller.selectedIndices.length})',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                  ],
                  TextButton(
                    onPressed: controller.toggleEditMode,
                    child: Text(
                      controller.isEditMode.value ? 'Cancel' : 'Edit',
                      style: TextStyle(color: Color(0xFFFF00C7)),
                    ),
                  ),
                ],
              ))
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFE5F1),
              Color(0xFFFFFFFF),
            ],
            stops: [0.0, 0.5],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(child: _buildWorksGrid()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWorksGrid() {
    return Obx(() {
      if (controller.works.isEmpty) {
        return Center(
          child: Text(
            'No works yet',
            style: TextStyle(
              fontSize: 16.sp,
              color: Color(0xFF999999),
            ),
          ),
        );
      }
      return GridView.builder(
        padding: EdgeInsets.all(16.w),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 12.h,
          childAspectRatio: 1.0,
        ),
        itemCount: controller.works.length,
        itemBuilder: (context, index) {
          return _buildWorkItem(index);
        },
      );
    });
  }

  Widget _buildWorkItem(int index) {
    return Obx(() {
      final work = controller.works[index];
      final isSelected = controller.selectedIndices.contains(index);
      final isEditMode = controller.isEditMode.value;

      return GestureDetector(
        onTap: () => controller.onWorkTap(index),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.w),
            border: isEditMode && isSelected
                ? Border.all(
                    color: Color(0xFFFF00C7),
                    width: 2,
                  )
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12.w),
                child: Image.memory(
                  work.image,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Color(0xFFF5F5F5),
                      child: Icon(Icons.error),
                    );
                  },
                ),
              ),
              if (isEditMode)
                Positioned(
                  top: 8.w,
                  right: 8.w,
                  child: Icon(
                    isSelected ? Icons.check_circle : Icons.circle_outlined,
                    color: isSelected ? primaryColor : Colors.grey,
                    size: 20.w,
                  ),
                ),
              if (!isEditMode)
                Positioned(
                  bottom: 8.w,
                  right: 8.w,
                  child: GestureDetector(
                    onTap: () => controller.saveToGallery(index),
                    child: Container(
                      padding: EdgeInsets.all(4.w),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(20.w),
                      ),
                      child: Icon(
                        Icons.download,
                        color: Colors.white,
                        size: 13.w,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }
}

class ImageViewerPage extends StatefulWidget {
  final List<Uint8List> images;
  final int initialIndex;
  final Function(int)? onSave;

  const ImageViewerPage({
    Key? key,
    required this.images,
    this.initialIndex = 0,
    this.onSave,
  }) : super(key: key);

  @override
  State<ImageViewerPage> createState() => ImageViewerPageState();
}

class ImageViewerPageState extends State<ImageViewerPage> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          if (widget.onSave != null)
            IconButton(
              icon: Icon(Icons.download),
              onPressed: () {
                widget.onSave?.call(_currentIndex);
              },
            ),
        ],
      ),
      body: PhotoViewGallery.builder(
        scrollPhysics: BouncingScrollPhysics(),
        builder: (BuildContext context, int index) {
          return PhotoViewGalleryPageOptions(
            imageProvider: MemoryImage(widget.images[index]),
            initialScale: PhotoViewComputedScale.contained,
            minScale: PhotoViewComputedScale.contained,
            maxScale: PhotoViewComputedScale.covered * 2,
          );
        },
        itemCount: widget.images.length,
        loadingBuilder: (context, event) => Center(
          child: CircularProgressIndicator(),
        ),
        pageController: _pageController,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}

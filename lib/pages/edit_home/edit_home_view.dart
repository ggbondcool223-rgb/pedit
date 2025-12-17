import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:styled_widget/styled_widget.dart';
import 'edit_home_logic.dart';

class EditHomeView extends GetView<EditHomeLogic> {
  const EditHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
              _buildHeader(),
              _buildFeatureGrid(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Collage & Beautify',
            style: TextStyle(
              fontSize: 36.sp,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0B0B1E),
            ),
          ),
          SizedBox(height: 12.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Color(0xFFFF00C7), width: 2),
              borderRadius: BorderRadius.circular(20.w),
            ),
            child: Text(
              'Try Now',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: Color(0xFFFF00C7),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureGrid() {
    return Expanded(
      child: GridView.count(
        crossAxisCount: 3,
        padding: EdgeInsets.all(20.w),
        crossAxisSpacing: 20.w,
        mainAxisSpacing: 20.h,
        childAspectRatio: 0.8,
        children: [
          _buildFeatureItem(
            Icons.grid_on,
            'Collage',
            [Color(0xFFFF6B6B), Color(0xFFFF8E8E)],
            () => controller.onCollageTap(),
          ),
          _buildFeatureItem(
            Icons.view_module,
            'Free Collage',
            [Color(0xFF4ECDC4), Color(0xFF6EDCD4)],
            () => controller.onFreeCollageTap(),
          ),
          _buildFeatureItem(
            Icons.view_list,
            'Long Image',
            [Color(0xFFA8E6CF), Color(0xFFC8F4E0)],
            () => controller.onLongTap(),
          ),
          _buildFeatureItem(
            Icons.star,
            'Beautify',
            [Color(0xFFFFD93D), Color(0xFFFFE66D)],
            () => controller.onBeautifyTap(),
          ),
          _buildFeatureItem(
            Icons.photo_library,
            'Batch Edit',
            [Color(0xFF95E1D3), Color(0xFFB5F1E3)],
            () => controller.onBatchTap(),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(
    IconData icon,
    String label,
    List<Color> colors,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60.w,
            height: 60.w,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors,
              ),
              borderRadius: BorderRadius.circular(20.w),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 28.w),
          ),
          SizedBox(height: 12.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 14.sp,
              color: Color(0xFF0B0B1E),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}


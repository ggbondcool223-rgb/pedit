import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:photo_edit/main.dart';
import 'package:photo_edit/pages/settings/settings_view.dart';
import 'package:photo_edit/pages/works_home/works_home_logic.dart';
import 'photo_editor_tab_logic.dart';
import '../edit_home/edit_home_view.dart';
import '../works_home/works_home_view.dart';

class PhotoEditorTabView extends GetView<PhotoEditorTabLogic> {
  const PhotoEditorTabView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        physics: const NeverScrollableScrollPhysics(),
        controller: controller.pageController,
        children: [
          EditHomeView(),
          WorksHomeView(),
          SettingsView(),
        ],
      ),
      bottomNavigationBar: Obx(() => _navDecibelBars()),
    );
  }

  Widget _navDecibelBars() {
    return BottomNavigationBar(
      items: [
        BottomNavigationBarItem(
          icon: const Icon(
            Icons.home,
            size: 22,
            color: Colors.grey,
          ),
          activeIcon: Icon(Icons.home, size: 22, color: primaryColor),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: const Icon(
            Icons.photo,
            size: 22,
            color: Colors.grey,
          ),
          activeIcon: Icon(Icons.photo, size: 22, color: primaryColor),
          label: 'Works',
        ),
        BottomNavigationBarItem(
          icon: const Icon(
            Icons.settings,
            size: 22,
            color: Colors.grey,
          ),
          activeIcon: Icon(Icons.settings, size: 22, color: primaryColor),
          label: 'Setting',
        ),
      ],
      currentIndex: controller.currentIndex.value,
      onTap: (index) async {
        controller.currentIndex.value = index;
        controller.pageController.jumpToPage(index);
        if (index == 1) {
          WorksHomeLogic worksHomeLogic = Get.find<WorksHomeLogic>();
          worksHomeLogic.loadWorks();
        }
      },
    );
  }
}

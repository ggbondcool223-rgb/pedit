import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:photo_edit/pages/edit_library/edit_library_binding.dart';
import 'package:photo_edit/pages/edit_library/edit_library_view.dart';
import 'package:photo_edit/pages/edit_long/edit_long_binding.dart';
import 'package:photo_edit/pages/edit_long/edit_long_box.dart';
import 'package:photo_edit/pages/edit_long/edit_long_view.dart';
import 'package:styled_widget/styled_widget.dart';
import '../pages/photo_editor_tab/photo_editor_tab_binding.dart';
import '../pages/photo_editor_tab/photo_editor_tab_view.dart';
import '../pages/edit_home/edit_home_binding.dart';
import '../pages/edit_home/edit_home_view.dart';
import '../pages/edit_collage/edit_collage_binding.dart';
import '../pages/edit_collage/edit_collage_view.dart';
import '../pages/edit_free_collage/edit_free_collage_binding.dart';
import '../pages/edit_free_collage/edit_free_collage_view.dart';
import '../pages/edit_beautify/edit_beautify_binding.dart';
import '../pages/edit_beautify/edit_beautify_view.dart';
import '../pages/edit_batch/edit_batch_binding.dart';
import '../pages/edit_batch/edit_batch_view.dart';
import '../pages/works_home/works_home_binding.dart';
import '../pages/works_home/works_home_view.dart';
import '../pages/settings/settings_binding.dart';
import '../pages/settings/settings_view.dart';
import 'db_photo_editor/data.dart';

final Color primaryColor = Color(0xFFFF00C7);
final Color accentColor = Color(0xFF00D4FF);
final Color bgColor = Color(0xFFFFFFFF);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await Get.putAsync(() => PhotoEditorDB().init());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          title: 'Photo Editor',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            primaryColor: primaryColor,
            scaffoldBackgroundColor: bgColor,
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF0B0B1E),
                elevation: 0,
                scrolledUnderElevation: 0,
                foregroundColor: Colors.white,
                centerTitle: true,
                titleTextStyle: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 20,
                ),
              ),
              bottomNavigationBarTheme: BottomNavigationBarThemeData(
                type: BottomNavigationBarType.fixed,
                selectedItemColor: primaryColor,
                selectedLabelStyle: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
                backgroundColor: Colors.white,
              )
          ),
          initialRoute: '/',
          getPages: PEdit,
        );
      },
    );
  }
}

List<GetPage<dynamic>> PEdit = [
  GetPage(
    name: '/',
    page: () => EditLibraryView(),
    binding: EditLibraryBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/photo_editor_tab',
    page: () => PhotoEditorTabView(),
    binding: PhotoEditorTabBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/edit_home',
    page: () => EditHomeView(),
    binding: EditHomeBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/edit_long_box',
    page: () => EditLongBox(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/edit_long',
    page: () => EditLongPage(),
    binding: EditLongBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/edit_collage',
    page: () => EditCollageView(),
    binding: EditCollageBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/edit_free_collage',
    page: () => EditFreeCollageView(),
    binding: EditFreeCollageBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/edit_beautify',
    page: () => EditBeautifyView(),
    binding: EditBeautifyBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/edit_batch',
    page: () => EditBatchView(),
    binding: EditBatchBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/works_home',
    page: () => WorksHomeView(),
    binding: WorksHomeBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/settings',
    page: () => SettingsView(),
    binding: SettingsBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
];
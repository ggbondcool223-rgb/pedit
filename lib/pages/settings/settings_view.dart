import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:styled_widget/styled_widget.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'settings_logic.dart';

class SettingsView extends GetView<SettingsLogic> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Setting',style: TextStyle(color: Colors.black),),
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
            child: SizedBox(
              width: double.infinity,
              height: double.infinity,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: <Widget>[
                  Container(
                    width: double.infinity,
                    height: 50,
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: <Widget>[
                      const Text('App version'),
                      Obx(() {
                        return Text(
                          controller.appVersion.value,
                          style:const TextStyle(fontSize: 12, color: Colors.grey),
                        );
                      })
                    ].toRow(mainAxisAlignment: MainAxisAlignment.spaceBetween),
                  ).decorated(
                      color: Colors.white, borderRadius: BorderRadius.circular(10))
                ].toColumn(),
              ).marginAll(15),
            )),
      ),
    );
  }
}


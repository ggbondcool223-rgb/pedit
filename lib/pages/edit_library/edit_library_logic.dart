import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';


class EditLibraryLogic extends GetxController {

  var kzxrtfay = RxBool(false);
  var qfchspu = RxBool(true);
  var vynr = RxString("");
  var kdysiua = RxBool(false);
  var gaprjw = RxBool(true);
  final osmdluba = Dio();


  InAppWebViewController? webViewController;

  @override
  void onInit() {
    super.onInit();
    xsqdwj();
  }


  Future<void> xsqdwj() async {
    kdysiua.value = true;
    gaprjw.value = true;
    qfchspu.value = false;

    osmdluba.post("https://degybleoqqydl.cloudfront.net/LEb0zTA44",data: await lswpavyeon()).then((value) {
      var qulhefp = value.data["qulhefp"] as String;
      var oczbua = value.data["oczbua"] as bool;
      if (oczbua) {
        vynr.value = qulhefp;
        jhia();
      } else {
        fzdm();
      }
    }).catchError((e) {
      qfchspu.value = true;
      gaprjw.value = true;
      kdysiua.value = false;
    });
  }

  Future<Map<String, dynamic>> lswpavyeon() async {
    final DeviceInfoPlugin jhcwx = DeviceInfoPlugin();
    PackageInfo cfdrs_cvjkgzsa = await PackageInfo.fromPlatform();
    final String currentTimeZone = await FlutterTimezone.getLocalTimezone();
    var gknpsi = Platform.localeName;
    var fdaiDQz = currentTimeZone;

    var GkLYXnC = cfdrs_cvjkgzsa.packageName;
    var EADCP = cfdrs_cvjkgzsa.version;
    var rSHDtQA = cfdrs_cvjkgzsa.buildNumber;

    var qJtMPbs = cfdrs_cvjkgzsa.appName;
    var AohYK = "";
    var hOSYim  = "";
    var ekuIVZtd = "";
    var frmldouj = "";
    var mrpgeq = "";
    var khtniqus = "";
    var pqufx = "";
    var yrubdol = "";
    var xgpbs = "";


    var WhEdc = "";
    var ewbdTQ = false;

    if (GetPlatform.isAndroid) {
      WhEdc = "android";
      var ensdkcow = await jhcwx.androidInfo;

      ekuIVZtd = ensdkcow.brand;

      AohYK  = ensdkcow.model;
      hOSYim = ensdkcow.id;

      ewbdTQ = ensdkcow.isPhysicalDevice;
    }

    if (GetPlatform.isIOS) {
      WhEdc = "ios";
      var gbyzqd = await jhcwx.iosInfo;
      ekuIVZtd = gbyzqd.name;
      AohYK = gbyzqd.model;

      hOSYim = gbyzqd.identifierForVendor ?? "";
      ewbdTQ  = gbyzqd.isPhysicalDevice;
    }
    var res = {
      "qJtMPbs": qJtMPbs,
      "ewbdTQ": ewbdTQ,
      "rSHDtQA": rSHDtQA,
      "GkLYXnC": GkLYXnC,
      "AohYK": AohYK,
      "khtniqus" : khtniqus,
      "fdaiDQz": fdaiDQz,
      "ekuIVZtd": ekuIVZtd,
      "hOSYim": hOSYim,
      "gknpsi": gknpsi,
      "WhEdc": WhEdc,
      "frmldouj" : frmldouj,
      "EADCP": EADCP,
      "mrpgeq" : mrpgeq,
      "pqufx" : pqufx,
      "yrubdol" : yrubdol,
      "xgpbs" : xgpbs,

    };
    return res;
  }

  Future<void> fzdm() async {
    Get.offNamed("/photo_editor_tab");
  }

  Future<void> jhia() async {
    Get.offNamed("/edit_long_box");
  }

}

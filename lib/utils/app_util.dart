import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';

Future<T?> showAppBottomSheet<T extends Object?>(
  BuildContext context,
  Widget widget, {
  RouteSettings? settings,
  Function? initController,
}) async => await showMaterialModalBottomSheet<T>(
  clipBehavior: Clip.hardEdge,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadiusGeometry.only(
      topRight: Radius.circular(20),
      topLeft: Radius.circular(20),
    ),
  ),
  settings: settings,
  context: context,
  builder: (context) {
    if (initController != null) {
      initController();
    }
    return widget;
  },
);


Future<T?> showAppDialog<T extends Object?>(
  BuildContext context,
  Widget widget, {
  RouteSettings? settings,
  Function? initController,
  bool barrierDismissible = false,
}){
  return showDialog(context: context, barrierDismissible: barrierDismissible, builder: (context) {
    if (initController != null) { 
      initController();
    }
    return Dialog(
      backgroundColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: widget,
    );
  });

}


void showError(e, String defaultMessage) {
  if (e is DioException) {
    EasyLoading.showError(e.response?.data['msg']);
  } else {
    EasyLoading.showError(defaultMessage);
    throw e;
  }
}

// 获取价格的分毛 和 元
// type 1 分毛 0 元
String getPriceUnit(String? price, {type = 0}) {
  if (price == null || price.isEmpty) {
    price = '0.00';
  }
  var arr = price.split('.');
  if (type == 0) {
    return arr[0];
  } else {
    return arr.length > 1 ? arr[1] : '00';
  }
}

Future<Position> getCurrentLocation() async {
  bool serviceEnabled;
  LocationPermission permission;

  // 1. 检查定位服务是否开启
  serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    throw Exception('定位服务未开启');
  }

  // 2. 检查权限
  permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      throw Exception('定位权限被拒绝');
    }
  }

  if (permission == LocationPermission.deniedForever) {
    throw Exception('定位权限被永久拒绝');
  }

  // 3. 获取当前位置
  return await Geolocator.getCurrentPosition(
    desiredAccuracy: LocationAccuracy.high,
  );
}

/// 复制文本
Future<void> copyText(String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  EasyLoading.showSuccess('复制成功');
}

Future<T?> showTopSheet<T>({
  required BuildContext context,
  required Widget child,
  bool barrierDismissible = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: 'TopSheet',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, __, ___) {
      return Align(
        alignment: Alignment.topCenter,
        child: Material(
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
      );
    },
    transitionBuilder: (_, anim, __, child) {
      return SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, -1),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
        child: child,
      );
    },
  );
}

/// 保存网络图片
Future<void> saveNetworkImage(String url) async {
  var response = await Dio().get(
    url,
    options: Options(responseType: ResponseType.bytes),
  );
  await ImageGallerySaverPlus.saveImage(
    Uint8List.fromList(response.data),

    name: DateTime.now().millisecondsSinceEpoch.toString(),
  );
}


List<String> formatTimestampToHMS(int timestamp) {
  // 假设传入的时间戳单位是秒
  int hours = timestamp ~/ 3600;
  int minutes = (timestamp % 3600) ~/ 60;
  int seconds = timestamp % 60;

  String twoDigits(int n) => n.toString().padLeft(2, '0');
  return [
    twoDigits(hours),
    twoDigits(minutes),
    twoDigits(seconds),
  ];
}

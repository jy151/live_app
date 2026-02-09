import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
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
      insetPadding: EdgeInsets.zero,
      backgroundColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(child: widget),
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


/// 格式化时间，类似微信消息列表的时间显示
/// 例如：
/// - 今天: 09:30
/// - 昨天: 昨天 14:30
/// - 今年: 04-23 16:11
/// - 非今年: 2022-10-08 12:22
String formatWeChatTime(DateTime dateTime) {
  final now = DateTime.now();

  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(Duration(days: 1));

  final date = DateTime(dateTime.year, dateTime.month, dateTime.day);

  if (date == today) {
    // 今天
    return "${dateTime.hour.toString().padLeft(2,'0')}:${dateTime.minute.toString().padLeft(2,'0')}";
  } else if (date == yesterday) {
    // 昨天
    return "昨天 ${dateTime.hour.toString().padLeft(2,'0')}:${dateTime.minute.toString().padLeft(2,'0')}";
  } else if (dateTime.year == now.year) {
    // 今年
    return "${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} "
        "${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";
  } else {
    // 往年
    return "${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2,'0')} "
        "${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";
  }
}


void callPhone(String phone) {
  launchUrl(Uri.parse('tel:$phone'));
}


void openAmap(double lat, double lng) async {
  final uri = Uri.parse(
    'amapuri://route/plan/?dlat=$lat&dlon=$lng&dname=目的地&dev=0&t=0'
  );

  if (await canLaunchUrl(uri)) {
    await launchUrl(uri);
  } else {
    // 没装高德，兜底用网页
    await launchUrl(Uri.parse(
      'https://uri.amap.com/navigation?to=$lng,$lat'
    ));
  }
}